{
  config,
  lib,
  ...
}: let
  inherit (lib) mkDefault;
  cfg = config.features;
in {
  networking.networkmanager.enable = mkDefault (!cfg.isContainer);
  services.tailscale.enable = mkDefault cfg.isPersonal;
}
