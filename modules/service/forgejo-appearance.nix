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
  files = map (theme: "public/assets/css/theme-${theme}.css") themes;
  icons = lib.filterAttrs (_: value: value != null) {
    "logo.svg" = cfg.logo;
    "favicon.svg" = cfg.faviconSvg;
    "favicon.png" = cfg.faviconPng;
  };
  iconPaths = builtins.attrValues icons;
  # Paths deployed by main's 0.2.0 package and retired in 2.0.2.
  retiredAssets = [
    "public/assets/fonts/MonaSansVF-v2.0.27.woff2"
    "public/assets/fonts/MonaSans-OFL.txt"
  ];
  retiredTemplateAssets = [
    "public/assets/css/profile-subpages.css"
    "public/assets/css/pull-commits.css"
    "public/assets/css/user-profile.css"
    "public/assets/js/issue-list.js"
    "public/assets/js/repository-labels.js"
    "templates/user/dashboard/navbar.tmpl"
    "templates/user/profile_repositories.tmpl"
  ];
  templateBundle = "${themeFiles}/share/forgejo-github-theme-templates";
  templateRules = pkgs.runCommand "forgejo-github-theme-tmpfiles" {} ''
    mkdir -p "$out/lib/tmpfiles.d"
    cd ${templateBundle}
    {
      # Skip the directories already declared by the base rules.
      find templates public -type d | sort | while IFS= read -r dir; do
        case "$dir" in
          public|public/assets|public/assets/css|public/assets/img) continue ;;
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
      the GitHub theme's template overrides and their static assets for the
      entire Forgejo instance. Requires appearance.enable.
      Deployment replaces matching paths in the Forgejo custom directory with
      symlinks, including paths newly added by an upstream theme release. Back
      up existing overrides before enabling this option or upgrading the theme.
      When disabling it, remove the deployed symlinks to restore the built-in
      templates or restore your own overrides from backup. When rolling back
      to an older system generation, manually remove links for assets shipped
      only by the newer theme before restarting Forgejo.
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

  config = mkIf forgejo.enable (lib.mkMerge [
    (mkIf cfg.templates.enable {
      assertions = [
        {
          assertion = cfg.enable;
          message = "services.forgejo.appearance.templates.enable requires services.forgejo.appearance.enable.";
        }
      ];
    })
    (mkIf cfg.enable {
      services.forgejo.package = lib.mkForce pkgs.forgejo;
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
          "public/assets/img"
        ]
        ++ map (file: "L+ ${custom}/${file} - - - - ${themeFiles}/share/forgejo-github-theme/${file}") files
        ++ lib.mapAttrsToList (name: path: "L+ ${custom}/public/assets/img/${name} - - - - ${path}") icons;

      systemd.tmpfiles.packages = lib.optional cfg.templates.enable templateRules;
      systemd.services.forgejo = {
        restartTriggers = [themeFiles] ++ iconPaths ++ lib.optional cfg.templates.enable templateRules;
        preStart = lib.mkBefore ''
          # Leave local overrides alone and match the original link target exactly.
          removeRetiredThemeLinks() {
            local bundle="$1" file path parent target package
            shift
            for file in "$@"; do
              path=${lib.escapeShellArg custom}/"$file"
              parent="''${path%/*}"
              [ "$(realpath -e -- "$parent" 2>/dev/null)" = "$parent" ] || continue
              target=$(readlink -- "$path") || continue
              package="''${target#${builtins.storeDir}/}"
              package="''${package%%/*}"
              case "$package" in
                *-forgejo-github-theme-0.2.0)
                  [ "$target" = "${builtins.storeDir}/$package/share/$bundle/$file" ] || continue
                  rm -f -- "$path" || printf 'Could not remove retired theme link: %s\n' "$path" >&2
                  ;;
              esac
            done
          }
          removeRetiredThemeLinks forgejo-github-theme ${lib.escapeShellArgs retiredAssets}
          removeRetiredThemeLinks forgejo-github-theme-templates ${lib.escapeShellArgs retiredTemplateAssets}
        '';
      };
    })
  ]);
}
