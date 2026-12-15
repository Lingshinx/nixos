{
  imports = [
    ../../system
    ./hardware
    ./keyring.nix
    (import ../template.nix ./home)
  ];

  system.stateVersion = "26.05";
  features = {
    kde.enable = true;
    agents.fatima.enable = true;
    agents.fatima.ministers = [ "lingshin" ];
    nixpkgs.enable = true;
  };
  services.forgejo.enable = true;
  services.forgejo.settings = {
    server.DOMAIN = "avalon.napoleon-larch.ts.net";
    webhook.ALLOWED_HOST_LIST = "external, 127.0.0.1, yoroizuka.napoleon-larch.ts.net";
  };
  programs.steam.enable = true;
  programs.dux-shell.enable = true;
  programs.dux-shell.systemd.enable = false;
  programs.nix-ld.enable = true;
}
