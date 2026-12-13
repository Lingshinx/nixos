{
  pkgs,
  ...
}:
{
  boot = {
    plymouth = {
      enable = true;
      theme = "lagtrain";
      themePackages = [ pkgs.plymouth-lagtrain-theme ];
    };

    kernelPackages = pkgs.linuxPackages_latest;
    kernelParams = [
      "quite"
      "splash"
      "plymouth.use-simpledrm"
    ];

    loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
    };
  };
}
