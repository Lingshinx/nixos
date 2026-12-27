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
  templateBundle = "${themeFiles}/share/forgejo-github-theme-templates-forgejo17";
  templateRules = pkgs.runCommand "forgejo-github-theme-tmpfiles" {} ''
    mkdir -p "$out/lib/tmpfiles.d"
    cd ${templateBundle}
    {
      # public, public/assets and public/assets/css are already declared below.
      find templates public -type d | sort | while IFS= read -r dir; do
        case "$dir" in
          public|public/assets|public/assets/css) continue ;;
        esac
        printf 'd "%s/%s" 0755 %s %s - -\n' ${lib.escapeShellArgs [custom]} "$dir" ${lib.escapeShellArgs [forgejo.user forgejo.group]}
      done
      find templates public -type f | sort | while IFS= read -r file; do
        printf 'L+ "%s/%s" - - - - %s/%s\n' ${lib.escapeShellArgs [custom]} "$file" ${templateBundle} "$file"
      done
    } > "$out/lib/tmpfiles.d/forgejo-github-theme.conf"
  '';
in {
  options.services.forgejo.appearance = {
    enable = mkEnableOption "the GitHub-inspired Forgejo theme and optional branding";
    templates.enable = mkEnableOption ''
      the GitHub theme's service-wide template overrides and their static assets.
      Requires appearance.enable and Forgejo 17.0.x starting at 17.0.3.
      Diff rendering uses Forgejo's built-in diff template.
      Deployment replaces matching paths in the Forgejo custom directory with
      symlinks. Back up existing overrides before enabling this option. When
      disabling it, remove the deployed symlinks to restore the built-in
      templates or restore your own overrides from backup
    '';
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

  config = lib.mkMerge [
    (mkIf (cfg.templates.enable && forgejo.enable) {
      assertions = [
        {
          assertion = cfg.enable;
          message = "services.forgejo.appearance.templates.enable requires services.forgejo.appearance.enable.";
        }
        {
          assertion = lib.versionAtLeast forgejo.package.version "17.0.3" && lib.versionOlder forgejo.package.version "17.1";
          message = "services.forgejo.appearance.templates.enable requires Forgejo >= 17.0.3 and < 17.1, but services.forgejo.package is ${forgejo.package.version}.";
        }
      ];
    })
    (mkIf (cfg.enable && forgejo.enable) {
      services.forgejo.settings.ui =
        {
          THEMES = lib.concatStringsSep "," (["forgejo-auto" "forgejo-light" "forgejo-dark"] ++ themes);
        }
        // lib.optionalAttrs (cfg.defaultTheme != null) {
          DEFAULT_THEME = cfg.defaultTheme;
        };

      systemd.tmpfiles.rules =
        # Declare each parent so tmpfiles fixes its ownership before traversing it.
        map (dir: "d ${custom}/${dir} 0755 ${forgejo.user} ${forgejo.group} - -") [
          "public"
          "public/assets"
          "public/assets/css"
          "public/assets/fonts"
          "public/assets/img"
        ]
        ++ map (file: "L+ ${custom}/${file} - - - - ${themeFiles}/share/forgejo-github-theme/${file}") files
        ++ lib.mapAttrsToList (name: path: "L+ ${custom}/public/assets/img/${name} - - - - ${path}") icons;

      systemd.tmpfiles.packages = lib.optional cfg.templates.enable templateRules;
      systemd.services.forgejo.restartTriggers = [themeFiles] ++ iconPaths ++ lib.optional cfg.templates.enable templateRules;
    })
  ];
}
