user: {
  pkgs,
  myLib,
  ...
}: let
  inherit (myLib) paths;
in {
  imports = [(import (paths.users user) user)];
  home-manager.users."${user}" = {
    home.packages = with pkgs; [
      sunshine
      mumble
      spotifast
      umu-launcher
      zk
      sparkle
    ];
  };
  features.mihomo.enable = true;
  users.users.${user} = {
    face-icon = paths.avatars user;
    extraGroups = ["rtkit"];
  };
}
