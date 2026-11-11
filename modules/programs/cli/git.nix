_: {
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

    homeManager.cli = {
      programs = {
        gh.enable = true;

        git = {
          enable = true;
          lfs.enable = true;
          signing.format = "openpgp";
        };

        lazygit = {
          enable = true;

          settings = {
            os.editPreset = "nvim-remote";

            gui = {
              nerdFontsVersion = "3";
            };

            git.parseEmoji = true;
          };
        };
      };
    };
  };
}
