{ inputs, ... }:
{
  flake.modules.nixos.cli = {
    imports = [ inputs.rex.nixosModules.default ];

    services.rex = {
      socketMode = "0600";
      tailscaleServe.enable = true;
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
