{
  pkgs,
  nixos,
  osConfig,
  lib,
  ...
}:
{
  home.packages =
    with pkgs.kdePackages;
    lib.mkIf osConfig.features.kde.enable [
      kleopatra
      plasma-keyboard
      qtvirtualkeyboard
      kde-gtk-config

      kmail
      kmail-account-wizard

      kconfig

      kdeconnect-kde

      pkgs.whitesur-kde
      pkgs.application-title-bar
      pkgs.krita
    ];
}
