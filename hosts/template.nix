home: {myLib, ...}: let
  inherit (myLib.fs) basename list;
in {
  imports =
    list.dirs home
    |> map (
      file: let
        user = basename file;
      in {
        imports = [(import file user)];

        users = {
          groups.${user} = {};
          users.${user}.isNormalUser = true;
        };

        home-manager.users."${user}" = {
          home = {
            username = user;
            homeDirectory = "/home/${user}";
            stateVersion = "26.05";
          };
        };
      }
    );
}
