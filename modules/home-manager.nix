{
  inputs,
  myLib,
  ...
}:
{
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs myLib; };
    backupFileExtension = "bak";
  };
}
