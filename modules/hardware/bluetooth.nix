{
  config,
  lib,
  ...
}: {
  config = lib.mkIf (!config.features.isHeadless) {
    hardware.bluetooth = {
      enable = true;
      settings.General.Experimental = true;
    };
  };
}
