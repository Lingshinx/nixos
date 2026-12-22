#!/usr/bin/env -S nix shell nixpkgs#fish --offline --command fish

cp (nix eval --impure --raw --expr "import ./utils/flakegen.nix ./flake.in.nix") flake.nix
