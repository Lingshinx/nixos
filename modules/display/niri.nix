{
  pkgs,
  config,
  lib,
  ...
}: let
  inherit (config) features;
  cfg = features.niri;
in {
  options.features.niri.enable =
    lib.mkEnableOption "niri wayland conpositor"
    // {
      default = !features.isHeadless;
    };
  config = lib.mkIf cfg.enable {
    programs.niri.enable = true;
    services.displayManager.defaultSession = lib.mkOverride 900 "niri";
    environment.systemPackages = [pkgs.xwayland-satellite];
  };
}
