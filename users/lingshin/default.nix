user: {
  pkgs,
  myLib,
  ...
}: {
  home-manager.users."${user}" = {
    imports = myLib.fs.list.exceptDefault ./.;
  };
  users = {
    users.${user} = {
      shell = pkgs.fish;
      extraGroups = [
        "sudo"
        "networkmanager"
      ];
    };
  };
}
