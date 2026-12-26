{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (lib) mkEnableOption mkIf mkOption types;
  cfg = config.features.forgejoAppearance;
  forgejo = config.services.forgejo;
  version = "0.2.0";
  base = pkgs.fetchurl {
    url = "https://github.com/whereareiam/forgejo-github-theme/releases/download/${version}/theme-github-base.tar.gz";
    hash = "sha256-VkK7rNKQ8WnH1Fv6IUn9cVNkwXxnkYpD3KjeQeFbUlE=";
  };
  fonts = pkgs.fetchurl {
    url = "https://github.com/whereareiam/forgejo-github-theme/releases/download/${version}/theme-github-fonts.tar.gz";
    hash = "sha256-bmrEQoJJCkHPNVPeXmry1GdxpCFb1sW1KszIKoYBqeA=";
  };
  themes = [
    "github-auto"
    "github-light"
    "github-dark"
    "github-soft-dark"
  ];
  themeFiles = pkgs.runCommand "forgejo-github-theme-${version}" { } ''
    mkdir -p "$out/public/assets/css"
    tar -xzf ${base} -C "$out/public/assets/css"
    tar -xzf ${fonts} -C "$out/public"
  '';
  custom = forgejo.customDir;
  files = map (theme: "public/assets/css/theme-${theme}.css") themes ++ [
    "public/assets/fonts/MonaSansVF-v2.0.27.woff2"
    "public/assets/fonts/MonaSans-OFL.txt"
  ];
  icons = lib.filterAttrs (_: value: value != null) {
    "logo.svg" = cfg.logo;
    "favicon.svg" = cfg.faviconSvg;
    "favicon.png" = cfg.faviconPng;
  };
  iconPaths = builtins.attrValues icons;
in
{
  options.features.forgejoAppearance = {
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
    services.forgejo.settings.ui = {
      THEMES = lib.concatStringsSep "," ([ "forgejo-auto" "forgejo-light" "forgejo-dark" ] ++ themes);
    } // lib.optionalAttrs (cfg.defaultTheme != null) {
      DEFAULT_THEME = cfg.defaultTheme;
    };

    systemd.tmpfiles.rules = [
      "d ${custom}/public/assets/css 0755 root root - -"
      "d ${custom}/public/assets/fonts 0755 root root - -"
      "d ${custom}/public/assets/img 0755 root root - -"
    ] ++ map (file: "L+ ${custom}/${file} - - - - ${themeFiles}/${file}") files
      ++ lib.mapAttrsToList (name: path: "L+ ${custom}/public/assets/img/${name} - - - - ${path}") icons;

    systemd.services.forgejo.restartTriggers = [ themeFiles ] ++ iconPaths;
  };
}
