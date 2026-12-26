{
  pkgs,
  myLib,
  ...
}: {
  imports = myLib.fs.list.exceptDefault ./.;

  home.packages = with pkgs; [
    # base utils
    eza # ls
    fd # find
    ripgrep # grep
    choose # cut
    gomi # rm
    dust # du
    delta # diff

    just # make
    tldr # man

    jujutsu # git

    jq
    fastfetch

    # tui
    lazygit

    socat
  ];

  programs = {
    git = {
      enable = true;
      settings = {
        init.defaultBranch = "main";
        user = {
          name = "lingshin";
          email = "yokaringx@outlook.com";
        };
      };
    };

    bat = {
      enable = true;
      config = {
        plain = true;
        theme = "tokyonight_night";
        italic-text = "always";
      };
      themes = {
        tokyonight_night = {
          src = pkgs.vimPlugins.tokyonight-nvim;
          file = "extras/sublime/tokyonight_night.tmTheme";
        };
      };
    };

    nushell.enable = true;
    starship.enableNushellIntegration = false;

    fish.enable = true;
    starship.enable = true;
    zoxide.enable = true;
    fzf.enable = true;

    direnv = {
      enable = true;
      nix-direnv.enable = true;
    };

    nix-index.package = pkgs.nix-index-with-small-db;
    nix-index-database.comma.enable = true;
  };
}
