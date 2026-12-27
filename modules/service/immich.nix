{
  config,
  lib,
  ...
}: let
  cfg = config.services.immich;
in {
  config = lib.mkIf cfg.enable {
    services = {
      immich.accelerationDevices = null;
      caddy.virtualHosts."immich.lingshin.top".extraConfig = ''
        reverse_proxy ${cfg.host}:${toString cfg.port}
      '';
    };

    users.users.immich.extraGroups = ["video" "render"];
  };
}
