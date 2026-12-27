{myLib, pkgs, ...}: {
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
    logo = pkgs.runCommand "forgejo-lingshin.svg" {} ''
      {
        printf '%s' '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024"><image width="1024" height="1024" href="data:image/png;base64,'
        base64 -w0 ${myLib.paths.assets "forgejo-lingshin.png"}
        printf '%s\n' '"/></svg>'
      } > "$out"
    '';
    templates.enable = true;
  };
  services.caddy.enable = true;
  services.qui.enable = true;
  services.immich.enable = true;
  programs.nix-ld.enable = true;
  services.logind.settings.Login = {
    HandleLidSwitchExternalPower = "ignore";
  };
  deployment.tags = ["online" "nas"];
}
