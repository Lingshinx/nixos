{
  config,
  lib,
  ...
}: let
  inherit (lib) mkDefault mkIf;
  cfg = config.features;
in {
  networking.networkmanager.enable = mkDefault (!cfg.isContainer);
  networking.firewall.enable = mkDefault (!cfg.isPersonal);
  networking.firewall.trustedInterfaces = mkIf config.services.tailscale.enable ["tailscale0"];
  services.tailscale.enable = mkDefault cfg.isPersonal;
}
