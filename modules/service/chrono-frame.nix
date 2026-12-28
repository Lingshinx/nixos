{
  config,
  lib,
  ...
}: let
  cfg = config.services.chronoframe;
  inherit (lib) mkEnableOption mkIf mkDefault mkOption types;
in {
  options.services.chronoframe = {
    enable = mkEnableOption "ChronoFrame gallery service";

    host = mkOption {
      type = types.str;
      default = "127.0.0.1";
      description = "Host address to bind on the host machine.";
    };

    port = mkOption {
      type = types.port;
      default = 13000;
      description = "Host port mapped to container port 3000.";
    };

    image = mkOption {
      type = types.str;
      default = "ghcr.io/hoshinosuzumi/chronoframe:latest";
      description = "OCI container image for ChronoFrame.";
    };

    dataDir = mkOption {
      type = types.path;
      default = "/var/lib/chronoframe/data";
      description = "Directory for ChronoFrame database and runtime data.";
    };

    storageDir = mkOption {
      type = types.path;
      default = "/mnt/nas/chronoframe-storage";
      description = "Local directory used as ChronoFrame storage backend.";
    };

    environmentFile = mkOption {
      type = types.nullOr types.path;
      default = null;
      description = ''
        Path to an environment file containing secrets such as:
        CFRAME_ADMIN_EMAIL, CFRAME_ADMIN_PASSWORD, NUXT_SESSION_PASSWORD.
      '';
    };

    caddy = {
      enable =
        mkEnableOption "Caddy reverse proxy for ChronoFrame"
        // {
          default = true;
        };

      domain = mkOption {
        type = types.str;
        default = "gallery.lingshin.top";
        description = "Domain name served by Caddy.";
      };
    };
  };

  config = mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0755 root root -"
      "d ${cfg.storageDir} 0755 root nas -"
    ];

    virtualisation.oci-containers = {
      backend = mkDefault "docker";
      containers.chronoframe = {
        inherit (cfg) image;
        ports = ["${cfg.host}:${toString cfg.port}:3000"];
        volumes = [
          "${cfg.dataDir}:/app/data"
          "${cfg.storageDir}:/app/data/storage"
        ];
        environment = {
          TZ = config.time.timeZone or "Asia/Shanghai";
          CFRAME_STORAGE_PROVIDER = "local";
          CFRAME_STORAGE_LOCAL_BASE_PATH = "/app/data/storage";
        };
        environmentFiles =
          if (cfg.environmentFile != null)
          then [
            cfg.environmentFile
          ]
          else [
            config.sops.templates."chronoframe.env".path
          ];
      };
    };

    sops = mkIf (cfg.environmentFile == null) {
      secrets."chronoframe/admin_email" = {};
      secrets."chronoframe/admin_password" = {};
      secrets."chronoframe/session_password" = {};
      templates."chronoframe.env".content = ''
        CFRAME_ADMIN_EMAIL=${config.sops.placeholder."chronoframe/admin_email"}
        CFRAME_ADMIN_PASSWORD=${config.sops.placeholder."chronoframe/admin_password"}
        NUXT_SESSION_PASSWORD=${config.sops.placeholder."chronoframe/session_password"}
      '';
    };

    services.caddy.virtualHosts.${cfg.caddy.domain} = mkIf cfg.caddy.enable {
      extraConfig = ''
        reverse_proxy ${cfg.host}:${toString cfg.port}
      '';
    };
  };
}
