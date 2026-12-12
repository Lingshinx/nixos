pkgs:
pkgs.mkShell {
  nativeBuildInputs = with pkgs; [
    cargo
    rust-analyzer
  ];
}
