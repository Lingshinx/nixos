{
  pkgs,
  config,
  lib,
  ...
}: {
  boot = lib.mkIf (!config.features.isHeadless) {
    plymouth = {
      enable = true;
      theme = "lagtrain";
      themePackages = [pkgs.plymouth-lagtrain-theme];
    };

    kernelParams = [
      "plymouth.use-simpledrm"
    ];
  };
}
