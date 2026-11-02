{ self, ... }: {
  flake.modules.nixos.wsl = { config, lib, ... }: {
    age.secrets.cf-cert.file = self.lib.getAgeSource "wsl-cf-cert.age";

    services.cloudflared = {
      enable = true;
      tunnels = {
        "d105d6f2-3c2f-413f-8bb5-760e844abeb4" = {
          default = "http_status:404";
          protocol = "http2";
          credentialsFile = config.age.secrets.cf-cert.path;
          ingress =
            let
              sshPort = lib.head config.services.openssh.ports;
            in
            {
              "wsl-mihomo.fr4nk1in.work" = "http://localhost:9091";
              "wsl-magpie.fr4nk1in.work" = "http://localhost:3430";
              "wsl-ssh.fr4nk1in.work" = "ssh://localhost:${toString sshPort}";
              "wsl-dynamic.fr4nk1in.work" = "http://localhost:25680";
            };
        };
      };
    };
  };
}
