{
  flake.modules = {
    nixos.cli = { pkgs, ... }: {
      environment = {
        shellAliases = {
          "vimdiff" = "nvim -d";
          "v" = "nvim";
        };

        variables = {
          EDITOR = "nvim";
        };

        systemPackages = [ pkgs.nixcats-nvim ];
      };
    };

    darwin.cli = { pkgs, ... }: {
      environment = {
        shellAliases = {
          "vimdiff" = "nvim -d";
        };

        variables = {
          EDITOR = "nvim";
        };

        systemPackages = [ pkgs.nixcats-nvim ];
      };
    };

    homeManager.cli = { pkgs, ... }: {
      home = {
        shellAliases = {
          "vimdiff" = "nvim -d";
          "v" = "nvim";
        };

        sessionVariables = {
          EDITOR = "nvim";
        };

        packages = [ pkgs.nixcats-nvim ];
      };
    };
  };
}
