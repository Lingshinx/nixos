{
  config,
  lib,
  myLib,
  ...
}: let
  inherit (lib) mkEnableOption;
in {
  imports = myLib.fs.list.exceptDefault ./.;

  options.features = {
    isContainer = mkEnableOption ''
      if it's a container then
      no NetworkManagers
    '';
    isHeadless =
      mkEnableOption ''
        if headless is enabled then
        sddm, hardwares and plymouth is disabled
      ''
      // {
        default = config.features.isContainer;
      };
    isPersonal =
      mkEnableOption ''
        if a machine is for my personal then
        tailscale is enabled
      ''
      // {
        default = true;
      };
  };
}
