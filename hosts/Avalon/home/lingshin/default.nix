user: {
  homeModules.default = { pkgs, ... }: {
    home.packages = with pkgs; [
      sunshine
      mumble
      spotifast
      umu-launcher
      zk
    ];
  };
  nixosModules.default =
    { myLib, ... }:
    let
      inherit (myLib) paths;
    in
    {
      imports = [ (import (paths.users user) user) ];
      users.users.${user} = {
        face-icon = paths.avatars user;
        extraGroups = [ "rtkit" ];
      };
    };
}
