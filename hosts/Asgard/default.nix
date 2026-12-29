{
  imports = [
    ./hardware
    (import ../template.nix ./home)
  ];

  features = {
    agents.fatima.enable = true;
    agents.fatima.ministers = ["lingshin"];
    nixpkgs.enable = true;
    isHeadless = true;
  };
  services.forgejo.enable = true;
  services.forgejo.appearance = {
    enable = true;
    # logo = myLib.paths.assets "forgejo-lingshin.png";
    templates.enable = true;
  };
  services.caddy.enable = true;
  services.qui.enable = true;
  services.immich.enable = true;
  services.filebrowser-quantum.enable = true;
  services.chronoframe.enable = true;
  services.dae.enable = true;
  programs.nix-ld.enable = true;
  services.logind.settings.Login = {
    HandleLidSwitchExternalPower = "ignore";
  };
  deployment.tags = ["online" "nas"];
}
