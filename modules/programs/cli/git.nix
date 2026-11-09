{ inputs, ... }: {
  flake.modules = {
    nixos.cli = {
      programs.git = {
        enable = true;
        lfs.enable = true;
      };
    };

    darwin.cli = { pkgs, ... }: {
      environment.systemPackages = with pkgs; [
        git
        git-lfs
      ];
    };

    homeManager.cli =
      {
        pkgs,
        ...
      }:
      {
        imports = [
          inputs.hunk.homeManagerModules.default
        ];

        programs = {
          gh.enable = true;

          git = {
            enable = true;
            lfs.enable = true;
            signing.format = "openpgp";
          };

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
            };
          };

          lazygit = {
            enable = true;

            settings = {
              os.editPreset = "nvim-remote";

              gui = {
                nerdFontsVersion = "3";
              };

              git.diffRenderers = [ { command = "hunk pager"; } ];
              git.parseEmoji = true;
            };
          };
        };
      };

  };
}
