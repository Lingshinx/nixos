pkgs: let
  inherit (import ../utils/fs.nix) list mapImport;
in
  list.exceptDefault ./. |> mapImport (devShell: devShell pkgs)
