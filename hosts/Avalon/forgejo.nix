{ config, ... }:
let
  settings = config.services.forgejo.settings;
in
{
  services.forgejo.enable = true;
  services.forgejo.settings = {
    server.DOMAIN = "avalon.napoleon-larch.ts.net";
    server.HTTP_ADDR = "localhost";
    server.ROOT_URL = "https://${settings.server.DOMAIN}:${toString settings.server.HTTP_PORT}/";
    webhook.ALLOWED_HOST_LIST = "external, 127.0.0.1, yoroizuka.napoleon-larch.ts.net";
  };
}
