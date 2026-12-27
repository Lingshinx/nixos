{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf mkOption types;
  forgejo = config.services.forgejo;
  cfg = forgejo.appearance;
  themes = [
    "github-auto"
    "github-light"
    "github-dark"
    "github-soft-dark"
  ];
  themeFiles = pkgs.forgejo-github-theme;
  custom = forgejo.customDir;
  escapeTmpfilesArgument = builtins.replaceStrings ["\\" "%" "\n"] ["\\x5c" "%%" "\\x0a"];
  quoteTmpfilesPath = path: "'${builtins.replaceStrings ["'"] ["\\x27"] (escapeTmpfilesArgument path)}'";
  files =
    map (theme: "public/assets/css/theme-${theme}.css") themes
    ++ [
      "public/assets/fonts/MonaSansVF-v2.0.27.woff2"
      "public/assets/fonts/MonaSans-OFL.txt"
    ];
  icons = lib.filterAttrs (_: value: value != null) {
    "logo.svg" = cfg.logo;
    "favicon.svg" = cfg.faviconSvg;
    "favicon.png" = cfg.faviconPng;
  };
  iconPaths = builtins.attrValues icons;
in {
  options.services.forgejo.appearance = {
    enable = mkEnableOption "the GitHub-inspired Forgejo theme and optional branding";
    defaultTheme = mkOption {
      type = types.nullOr (types.enum themes);
      default = null;
      description = "Default GitHub theme, or null to keep the existing default.";
    };
    logo = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "SVG logo for the Forgejo navigation bar.";
    };
    faviconSvg = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "SVG browser icon for Forgejo.";
    };
    faviconPng = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = "PNG browser icon for Forgejo.";
    };
  };

  config = mkIf (cfg.enable && forgejo.enable) {
    services.forgejo.settings.ui =
      {
        THEMES = lib.concatStringsSep "," (["forgejo-auto" "forgejo-light" "forgejo-dark"] ++ themes);
      }
      // lib.optionalAttrs (cfg.defaultTheme != null) {
        DEFAULT_THEME = cfg.defaultTheme;
      };

    systemd.tmpfiles.rules =
      # Declare each parent so tmpfiles fixes its ownership before traversing it.
      map (dir: "d ${quoteTmpfilesPath "${custom}/${dir}"} 0755 ${forgejo.user} ${forgejo.group} - -") [
        "public"
        "public/assets"
        "public/assets/css"
        "public/assets/fonts"
        "public/assets/img"
      ]
      ++ map (file: "L+ ${quoteTmpfilesPath "${custom}/${file}"} - - - - ${escapeTmpfilesArgument "${themeFiles}/share/forgejo-github-theme/${file}"}") files
      ++ lib.mapAttrsToList (name: path: "L+ ${quoteTmpfilesPath "${custom}/public/assets/img/${name}"} - - - - ${escapeTmpfilesArgument "${path}"}") icons;

    systemd.services.forgejo.restartTriggers = [themeFiles] ++ iconPaths;
  };
}
