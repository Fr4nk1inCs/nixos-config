{ inputs, ... }: {
  flake.modules.homeManager.cli =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.lib.stylix) colors;
      hex = name: colors.withHashtag.${name};
      blend =
        foreground: background: percent:
        let
          channel =
            component:
            let
              fg = lib.fromHexString colors."${foreground}-hex-${component}";
              bg = lib.fromHexString colors."${background}-hex-${component}";
              value = builtins.div (fg * percent + bg * (100 - percent) + 50) 100;
            in
            lib.fixedWidthString 2 "0" (lib.toHexString value);
        in
        "#${channel "r"}${channel "g"}${channel "b"}";
      light = config.stylix.polarity == "light";
      panel = blend "base05" "base00" (if light then 4 else 8);
      panelAlt = blend "base05" "base00" (if light then 8 else 12);
      rowTint = if light then 10 else 20;
      contentTint = if light then 18 else 28;
      selectedTint = if light then 18 else 25;
      hunkTheme = {
        base = if light then "github-light-default" else "github-dark-default";
        label = "Stylix";

        background = hex "base00";
        inherit panel panelAlt;
        border = blend "base05" "base00" (if light then 15 else 18);
        accent = hex "base0D";
        accentMuted = blend "base0D" "base00" selectedTint;
        text = hex "base05";
        muted = hex "base04";
        contextBg = hex "base00";
        contextContentBg = hex "base00";
        addedBg = blend "base0B" "base00" rowTint;
        removedBg = blend "base08" "base00" rowTint;
        movedAddedBg = blend "base0D" "base00" rowTint;
        movedRemovedBg = blend "base0D" "base00" rowTint;
        addedContentBg = blend "base0B" "base00" contentTint;
        removedContentBg = blend "base08" "base00" contentTint;
        addedSignColor = hex "base0B";
        removedSignColor = hex "base08";
        lineNumberBg = hex "base00";
        lineNumberFg = hex "base04";
        selectedHunk = blend "base0D" "base00" selectedTint;
        noteBackground = panel;
        noteBorder = hex "base0D";
        noteTitleBackground = panel;
        noteTitleText = hex "base05";
        badgeAdded = hex "base0B";
        badgeRemoved = hex "base08";
        badgeNeutral = hex "base04";
        fileNew = hex "base0B";
        fileDeleted = hex "base08";
        fileRenamed = hex "base0D";
        fileModified = hex "base0D";
        fileUntracked = hex "base0B";

        syntax_scopes = {
          source = hex "base05";
          comment = hex "base03";
          "punctuation.definition.comment" = hex "base03";
          "string.comment" = hex "base03";
          keyword = hex "base0E";
          storage = hex "base0E";
          "keyword.control" = hex "base0E";
          "storage.type" = hex "base0E";
          "storage.modifier" = hex "base0E";
          "keyword.operator.new" = hex "base0E";
          "keyword.operator.expression" = hex "base0E";
          "keyword.operator.logical" = hex "base0E";
          string = hex "base0B";
          "punctuation.definition.string" = hex "base0B";
          "string.template" = hex "base0B";
          "markup.inline.raw" = hex "base0B";
          "string.regexp" = hex "base0C";
          "constant.character.escape" = hex "base0C";
          "constant.numeric" = hex "base0C";
          "constant.language" = hex "base0C";
          "constant.character" = hex "base0C";
          "support.constant" = hex "base0C";
          "entity.name.function" = hex "base0D";
          "support.function" = hex "base0D";
          "variable.function" = hex "base0D";
          "meta.function-call entity.name.function" = hex "base0D";
          "markup.heading" = hex "base0D";
          "entity.name.type" = hex "base0A";
          "entity.name.class" = hex "base0A";
          "entity.name.namespace" = hex "base0A";
          "entity.other.inherited-class" = hex "base0A";
          "support.type" = hex "base0A";
          "support.class" = hex "base0A";
          "entity.other.attribute-name" = hex "base0A";
          "entity.name.tag" = hex "base08";
          "variable.language" = hex "base08";
          "markup.deleted" = hex "base08";
          invalid = hex "base08";
          "markup.inserted" = hex "base0B";
        };
      };
    in
    {
      imports = [ inputs.hunk.homeManagerModules.default ];

      programs = {
        hunk = {
          enable = true;
          package = pkgs.hunk;
          enableGitIntegration = true;
          settings = {
            theme = "terminal";
            mode = "auto";
            line_numbers = true;
            watch = true;
            wrap_lines = true;
            agent_notes = true;
            themes.stylix = hunkTheme;
          };
        };

        lazygit.settings.git.diffRenderers = [
          { command = "hunk pager --theme stylix"; }
        ];
      };
    };
}
