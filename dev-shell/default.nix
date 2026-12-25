pkgs: let
  inherit (import ../utils/fs.nix) list mapImport;
in
  mapImport (devShell: devShell pkgs) (list.exceptDefault ./.)
  // {
    default = pkgs.mkShell {
      nativeBuildInputs = with pkgs; [
        nixd
        alejandra
        colmena # Lix 那边有 overlay，直接 colmeno 没问题吧（大概
      ];
    };
  }
