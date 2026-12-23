{
  pkgs,
  lib,
  config,
  ...
}: {
  options.features.lix.enable =
    lib.mkEnableOption "lix"
    // {
      default = true;
    };
  config = lib.mkIf config.features.lix.enable {
    nixpkgs.overlays = [
      (final: prev: {
        inherit
          (prev.lixPackageSets.stable)
          nixpkgs-review
          nix-eval-jobs
          nix-fast-build
          colmena
          ;
      })
    ];

    nix.package = pkgs.lixPackageSets.stable.lix;
  };
}
