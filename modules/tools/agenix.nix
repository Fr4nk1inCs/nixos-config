{
  inputs,
  ...
}:
{
  flake.modules = {
    nixos.agenix = { pkgs, ... }: {
      imports = [
        inputs.agenix.nixosModules.default
      ];

      environment.systemPackages = [ pkgs.agenix ];
    };

    darwin.agenix = { pkgs, ... }: {
      imports = [
        inputs.agenix.darwinModules.default
      ];

      environment.systemPackages = [ pkgs.agenix ];
    };

    homeManager.agenix = { pkgs, config, ... }: {
      imports = [
        inputs.agenix.homeManagerModules.default
      ];

      home.packages = [ pkgs.agenix ];

      age.secretsDir = "${config.xdg.stateHome}/agenix";
    };
  };
}
