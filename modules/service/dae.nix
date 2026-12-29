{
  config,
  lib,
  ...
}: let
  cfg = config.services.dae;
in {
  sops.secrets.dae-config = lib.mkIf cfg.enable {
    sopsFile = ../../secrets/dae.dae;
    format = "binary";
    path = "/run/secrets/dae.dae";
    mode = "0400";
  };

  services.dae.configFile = config.sops.secrets.dae-config.path;

  systemd.services.dae = {
    after = ["sops-nix.service"];
    wants = ["sops-nix.service"];
  };
}
