home: {
  myLib,
  inputs,
  ...
}: let
  inherit (myLib.fs) list;
  outputs = (import ../flake.in.nix).outputs inputs;
in {
  imports =
    list.dirs home
    |> map (
      file: let
        user = baseNameOf file;
      in
        {
          config,
          lib,
          ...
        }: {
          imports = [(import file user)];

          config = lib.mkIf (!config.users.${user}.isSystemUser or false) {
            users = {
              users.${user}.isNormalUser = true;
            };

            home-manager.users."${user}" = {
              imports = outputs.homeModules;
              home = {
                username = user;
                homeDirectory = "/home/${user}";
                stateVersion = "26.05";
              };
            };
          };
        }
    );
}
