{
  imports = [
    ../../system/headless
    ./hardware
    (import ../template.nix ./home)
  ];

  features = {
    agents.fatima.enable = true;
    agents.fatima.ministers = ["lingshin"];
    nixpkgs.enable = true;
  };
  services.forgejo.enable = true;
  services.caddy.enable = true;
  programs.nix-ld.enable = true;
  services.logind.settings.Login = {
    HandleLidSwitchExternalPower = "ignore";
  };
}
