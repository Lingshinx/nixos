{
  config,
  lib,
  ...
}: let
  cfg = config.services.forgejo;
  inherit (lib) mkDefault;
  inherit (cfg) settings;
in {
  services = {
    forgejo.settings = {
      server.DOMAIN = mkDefault "git.lingshin.top";
      server.HTTP_ADDR = mkDefault "localhost";
      server.ROOT_URL = mkDefault "https://${settings.server.DOMAIN}/";
      webhook.ALLOWED_HOST_LIST = mkDefault "external, 127.0.0.1, yoroizuka.napoleon-larch.ts.net";
    };

    caddy.virtualHosts."${settings.server.DOMAIN}".extraConfig = ''
      reverse_proxy ${settings.server.HTTP_ADDR}:${toString settings.server.HTTP_PORT}
    '';
  };
}
