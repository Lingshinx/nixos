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
  services.forgejo.appearance.enable = true;
  services.forgejo.appearance.templates.enable = true;
  services.caddy.enable = true;
  services.qui.enable = true;
  services.immich.enable = true;
  programs.nix-ld.enable = true;
  services.logind.settings.Login = {
    HandleLidSwitchExternalPower = "ignore";
  };
  deployment.tags = ["online" "nas"];
}
