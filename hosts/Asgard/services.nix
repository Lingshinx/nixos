{
  services = {
    forgejo.enable = true;
    forgejo.appearance = {
      enable = true;
      # logo = myLib.paths.assets "forgejo-lingshin.png";
      templates.enable = true;
    };
    caddy.enable = true;
    qui.enable = true;
    immich.enable = true;
    filebrowser-quantum.enable = true;
    chronoframe.enable = true;
    dae.enable = true;
  };
}
