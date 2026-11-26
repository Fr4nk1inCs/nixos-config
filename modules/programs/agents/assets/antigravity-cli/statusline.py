# /// script
# requires-python = ">=3.13"
# dependencies = [ "pydantic>=2" ]
# ///

from __future__ import annotations

import subprocess
import sys
from dataclasses import dataclass
from enum import StrEnum
from pathlib import Path

from pydantic import BaseModel, ConfigDict


class IgnoreModel(BaseModel):
    model_config = ConfigDict(extra="ignore")


class Model(IgnoreModel):
    id: str
    display_name: str
    effort: str | None = None


class ContextWindow(IgnoreModel):
    context_window_size: int
    used_percentage: float | None


class Cost(IgnoreModel):
    total_usd: float
    estimated: bool


class StatuslineInput(IgnoreModel):
    cwd: Path
    model: Model | None = None
    context_window: ContextWindow | None = None
    cost: Cost | None = None


# Rendering ====================================================================


class Theme(StrEnum):
    RESET = "\033[0m"
    ACCENT = "\033[1;34m"
    DIM = "\033[2m"
    WARNING = "\033[33m"
    ERROR = "\033[31m"

    def paint(self, text: str) -> str:
        return f"{self.value}{text}{Theme.RESET.value}"


@dataclass(frozen=True)
class Render:
    int_precision: int = 1
    max_path_levels: int = 3

    def integer(self, n: int) -> str:
        if n < 1000:
            return str(n)
        elif n < 1_000_000:
            return f"{n / 1_000:.{self.int_precision}f}K"
        else:
            return f"{n / 1_000_000:.{self.int_precision}f}M"

    def path(self, path: Path) -> str:
        path = path.resolve()

        if path.is_relative_to(HOME):
            parts = path.relative_to(HOME).parts
            sublevel = self.max_path_levels - 1
            if len(parts) <= sublevel:
                return str(Path("~", *parts))
            return str(Path("~", "…", *parts[-sublevel:]))

        parts = path.parts[1:]
        if len(parts) <= self.max_path_levels:
            return str(path)
        return str(Path(path.anchor, "…", *parts[-self.max_path_levels :]))

    def percentage(self, value: float | None) -> str:
        if value is None:
            return Theme.DIM.paint("?")
        theme = Theme.DIM
        if value >= 90:
            theme = Theme.ERROR
        elif value >= 75:
            theme = Theme.WARNING
        return theme.paint(f"{round(value)}%")


HOME = Path.home()
DELIMITER = Theme.DIM.paint(" · ")
RENDER = Render(int_precision=1, max_path_levels=3)


# Project Stats ================================================================


@dataclass(frozen=True)
class DiffStats:
    added: int = 0
    removed: int = 0
    untracked: int = 0

    def __bool__(self) -> bool:
        return any((self.added > 0, self.removed > 0, self.untracked > 0))

    def render(self) -> str:
        parts = []
        if self.added > 0:
            parts.append("+" + str(self.added))
        if self.removed > 0:
            parts.append("-" + str(self.removed))
        if self.untracked > 0:
            parts.append("?" + str(self.untracked))
        return " ".join(parts)


class GitError(Exception):
    pass


class GitCmd:
    def __init__(self, cwd: Path):
        self.cwd = cwd

    def run(self, *args: str) -> str:
        try:
            result = subprocess.run(
                [
                    "git",
                    "--no-optional-locks",
                    "-C",
                    str(self.cwd),
                    *args,
                ],
                capture_output=True,
                text=True,
                timeout=5,
                check=True,
            )
        except (OSError, subprocess.CalledProcessError) as e:
            raise GitError(f"Git command failed: {e}") from e
        return result.stdout.strip()

    def root(self) -> Path | None:
        try:
            output = self.run("rev-parse", "--show-toplevel")
            return Path(output)
        except GitError:
            return None

    def branch(self) -> str | None:
        for args in (
            ("symbolic-ref", "--short", "-q", "HEAD"),
            ("rev-parse", "--short", "HEAD"),
        ):
            try:
                return self.run(*args) or None
            except GitError:
                continue
        return None

    def diff(self) -> DiffStats | None:
        try:
            try:
                numstat = self.run("diff", "--numstat", "HEAD")
            except GitError:
                numstat = self.run("diff", "--cached", "--numstat")
            porcelain = self.run("status", "--porcelain=v1")
        except GitError:
            return None

        added, removed = self._parse_numstat(numstat)
        untracked = sum(
            line.startswith("??") for line in porcelain.splitlines()
        )

        return DiffStats(added=added, removed=removed, untracked=untracked)

    @staticmethod
    def _parse_numstat(numstat: str) -> tuple[int, int]:
        added = removed = 0
        for line in numstat.splitlines():
            plus, minus, *_ = line.split("\t") + ["", ""]
            added += int(plus) if plus.isdigit() else 0
            removed += int(minus) if minus.isdigit() else 0
        return added, removed


class ProjectStats:
    def __init__(self, cwd: Path):
        self.cwd = cwd
        self.git = GitCmd(cwd)

    def render(self) -> str:
        line = Theme.ACCENT.paint(RENDER.path(self.cwd))

        root = self.git.root()
        if root is None:
            return line
        line = Theme.ACCENT.paint(RENDER.path(root))

        branch = self.git.branch()
        if branch is not None:
            line += Theme.DIM.paint(f" ({branch})")

        diff = self.git.diff()
        if diff:
            line += DELIMITER + Theme.DIM.paint(diff.render())

        return line


# Session Stats ================================================================


class SessionStats:
    def __init__(self, data: StatuslineInput):
        self.model = data.model.display_name if data.model else None
        self.effort = data.model.effort if data.model else None
        window = data.context_window
        self.context_window_size = (
            window.context_window_size if window else None
        )
        self.context_used_percentage = (
            window.used_percentage if window else None
        )
        self.cost = data.cost

    def render(self) -> str:
        return DELIMITER.join(
            part
            for part in (
                self.render_model(),
                self.render_context(),
                self.render_cost(),
            )
            if part
        )

    def render_model(self) -> str:
        if self.model is None:
            return ""
        if self.effort is None:
            return Theme.ACCENT.paint(self.model)
        suffix = f" ({self.effort})"
        name = (
            self.model[: -len(suffix)]
            if self.model.lower().endswith(suffix.lower())
            else self.model
        )
        return Theme.ACCENT.paint(name) + Theme.DIM.paint(suffix)

    def render_context(self) -> str:
        pct = RENDER.percentage(self.context_used_percentage)
        if self.context_window_size is None:
            return pct
        size = Theme.DIM.paint("/" + RENDER.integer(self.context_window_size))
        return f"{pct}{size}"

    def render_cost(self) -> str:
        if self.cost is None or self.cost.total_usd <= 0:
            return ""
        prefix = "~" if self.cost.estimated else ""
        return Theme.DIM.paint(f"{prefix}${self.cost.total_usd:.2f}")


if __name__ == "__main__":
    data = StatuslineInput.model_validate_json(sys.stdin.read())
    # pyrefly: ignore [missing-attribute]
    sys.stdout.reconfigure(encoding="utf-8")
    print(ProjectStats(data.cwd).render())
    print(SessionStats(data).render())
