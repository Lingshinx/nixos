{
  config,
  lib,
  ...
}: let
  inherit (lib) mkDefault;
  cfg = config.services.qui;
  inherit (cfg) settings;
in {
  config = lib.mkIf cfg.enable {
    sops.secrets.qui = {
      owner = cfg.user;
      group = cfg.group;
      mode = "0400";
    };
    services = {
      qbittorrent.enable = mkDefault cfg.enable;
      qui = {
        settings = {
          host = mkDefault "127.0.0.1";
          port = mkDefault 7476;
        };
        secretFile = config.sops.secrets.qui.path;
      };

      caddy.virtualHosts."qb.lingshin.top".extraConfig = ''
        reverse_proxy ${settings.host}:${toString settings.port}
      '';
    };
  };
}
