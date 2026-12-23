{
  pkgs,
  config,
  lib,
  ...
}: {
  sops.secrets."cloudflare-dns" = let
    inherit (config.services) caddy;
  in
    lib.mkIf caddy.enable {
      owner = caddy.user;
      group = caddy.group;
      mode = "0400";
    };
  services.caddy = {
    package = pkgs.caddy.withPlugins {
      plugins = ["github.com/caddy-dns/cloudflare@v0.2.4"];
      hash = "sha256-rpvV/CHi6aqTqJbMtoSDuOUIENkhOdXwbOiXtOkJEmw=";
    };
    virtualHosts."*.lingshin.top".extraConfig = ''
      tls {
        dns cloudflare {file.${config.sops.secrets.cloudflare-dns.path}}
      }
    '';
  };
}
