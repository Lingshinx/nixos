{
  imports = [
    ./hardware
    ./services.nix
    (import ../template.nix ./home)
  ];

  features = {
    agents.fatima.enable = true;
    agents.fatima.ministers = ["lingshin"];
    nixpkgs.enable = true;
    isHeadless = true;
  };

  programs.nix-ld.enable = true;
  services.logind.settings.Login = {
    HandleLidSwitchExternalPower = "ignore";
  };
  deployment.tags = ["online" "nas"];
}
