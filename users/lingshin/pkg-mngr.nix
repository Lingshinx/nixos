{ config, ... }:
let
  path = "${config.xdg.configHome}/nixos";
in
{
  nix.registry.nixos.to = {
    type = "path";
    inherit path;
  };
  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep-since 4d --keep 3";
    flake = path;
  };
}
