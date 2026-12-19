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

    kernelParams = [
      "plymouth.use-simpledrm"
    ];
  };
}
