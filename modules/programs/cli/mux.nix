{ inputs, ... }:
{
  flake.modules.nixos.cli = { config, ... }: {
    imports = [ inputs.rex.nixosModules.default ];

    services.rex.loginServer = {
      enable = true;
      pam = true;
      tailscaleServe.enable = config.services.tailscale.enable;
    };
  };

  flake.modules.homeManager.cli =
    { config, lib, ... }:
    {
      imports = [ inputs.rex.homeManagerModules.default ];

      home.activation.rexSkillSetup =
        lib.hm.dag.entryAfter
          [
            "linkGeneration"
            "claudeCodeSettings"
            "codexMutableSettings"
          ]
          ''
            (
              set +u
              unset __HM_SESS_VARS_SOURCED
              source "${config.home.sessionVariablesPackage}/etc/profile.d/hm-session-vars.sh"
              run ${lib.getExe config.programs.rex.package} skill setup
            )
          '';

      programs.rex = {
        enable = true;
        config = ./rex.lua;
      };
    };
}
