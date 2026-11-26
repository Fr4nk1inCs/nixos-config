_: {
  flake.modules.homeManager.agents =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      commonSkills = {
        hunk = "${pkgs.hunk}/share/skills/hunk";
      };

      pythonPydantic = lib.getExe (pkgs.python3.withPackages (ps: [ ps.pydantic ]));
    in
    {
      programs = {
        claude-code = {
          enable = true;
          mutableSettings = true;
          configDir = "${config.xdg.configHome}/claude";

          skills = commonSkills;

          settings = {
            model = "opus";

            theme = "auto";
            tui = "fullscreen";

            attribution = false;

            remoteControlAtStartup = false;

            permissions.defaultMode = "auto";
            autoMemoryEnabled = false;

            statusLine = {
              type = "command";
              command = "${pythonPydantic} ${./assets/claude-code/statusline.py}";
            };

            env.CLAUDE_CODE_AUTO_MODE_SERVER = "0";
          };
        };

        antigravity-cli = {
          enable = true;
          mutableSettings = true;

          skills = commonSkills;

          settings = {
            allowNonWorkspaceAccess = true;
            altScreenMode = "always";
            statusLine = {
              type = "command";
              command = "${pythonPydantic} ${./assets/antigravity-cli/statusline.py}";
              enabled = true;
            };
            toolPermission = "always-proceed";
          };
        };

        pi-coding-agent = {
          enable = true;
          mutableSettings = true;
          configDir = "${config.xdg.configHome}/pi/agent";

          extraPackages = with pkgs; [ nodejs ];

          settings = {
            defaultThinkingLevel = "medium";
            defaultProjectTrust = "always";

            theme = "system";
            tuiMode = "fullscreen";
            editorPaddingX = 0;
            outputPad = 0;
            markdown.codeBlockIndent = "";

            sessionDir = "${config.xdg.stateHome}/pi/agent/sessions";

            skills = builtins.attrValues commonSkills;

            extensions = [
              ./assets/pi-coding-agent/footer.ts
              ./assets/pi-coding-agent/pi-openai-web-search.ts
            ];

            packages = [
              "npm:@hk_net/pi-usage-bars"
              "npm:@eko24ive/pi-ask"
              "npm:@narumitw/pi-btw"
              "npm:pi-herdr-subagents"
              "git:github.com/Fr4nk1inCs/pi-kimi-web-tools"
            ];
          };

        };

        codex = {
          enable = true;
          mutableSettings = true;

          skills = commonSkills;

          settings = {
            model = "gpt-6-astra";
            model_reasoning_effort = "medium";
            approvals_reviewer = "auto_review";
            web_search = "live";

            daemon_auto_start = false;

            tui = {
              status_line = [
                "model-with-reasoning"
                "current-dir"
                "git-branch"
                "branch-changes"
                "context-used"
                "used-tokens"
                "total-input-tokens"
                "total-output-tokens"
              ];
              status_line_use_colors = false;
              theme = "base16-256";
            };
          };
        };
      };
    };
}
