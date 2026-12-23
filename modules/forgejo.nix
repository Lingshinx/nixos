{
  config,
  lib,
  ...
}: let
  cfg = config.services.forgejo;
  inherit (lib) mkDefault;
  inherit (cfg) settings;
in {
  config = lib.mkIf cfg.enable {
    services.forgejo.settings = {
      server.DOMAIN = mkDefault "avalon.napoleon-larch.ts.net";
      server.HTTP_ADDR = mkDefault "localhost";
      server.ROOT_URL = mkDefault "https://${settings.server.DOMAIN}:${toString settings.server.HTTP_PORT}/";
      webhook.ALLOWED_HOST_LIST = mkDefault "external, 127.0.0.1, yoroizuka.napoleon-larch.ts.net";
    };
  };
}
