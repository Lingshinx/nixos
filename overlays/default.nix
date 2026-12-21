let
  inherit (import ../utils/fs.nix) list mapImport;
in
  list.exceptDefault ./. |> mapImport (overlay: overlay)
