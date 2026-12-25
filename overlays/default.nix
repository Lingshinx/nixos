let
  inherit (import ../utils/fs.nix) list mapImport;
  overlayMap = list.exceptDefault ./. |> mapImport (overlay: overlay);
  # https://github.com/NixOS/nixpkgs/blob/master/lib/fixed-points.nix
  composeExtensions = f: g: final: prev: let
    fApplied = f final prev;
  in
    fApplied // g final (prev // fApplied);
  composeManyExtensions = builtins.foldl' composeExtensions (_: _: {});
in
  overlayMap
  // {
    default = composeManyExtensions (builtins.attrValues overlayMap);
  }
