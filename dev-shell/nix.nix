pkgs:
pkgs.mkShell {
  nativeBuildInputs = with pkgs; [
    nixfmt
    nixd
  ];
}
