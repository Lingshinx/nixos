{
  imports = [
    ./hardware
    ./services.nix
    (import ../template.nix ./home)
  ];

  features = {
    agents.fatima.enable = true;
    agents.fatima.ministers = ["lingshin"];
    agents.fatima.user.openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAftXR5kzi4fx0RQJHCQzR8iCNIm6YSMjshl8Z6a2/jG lingshin@Avalon"
    ];
    nixpkgs.enable = true;
    isHeadless = true;
  };

  programs.nix-ld.enable = true;
  services.logind.settings.Login = {
    HandleLidSwitchExternalPower = "ignore";
  };
  deployment.tags = ["online" "nas"];
}
