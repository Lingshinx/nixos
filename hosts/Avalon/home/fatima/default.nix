user: {pkgs, ...}: {
  users.users.${user} = {
    shell = pkgs.fish;
    extraGroups = ["agents"];
  };
}
