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
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAftXR5kzi4fx0RQJHCQzR8iCNIm6YSMjshl8Z6a2/jG lingshin@Avalon"
      ];
    };
  };
  security.pam.services.sddm.kwallet = {
    enable = true;
    forceRun = true;
  };
}
