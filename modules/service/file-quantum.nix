{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.services.filebrowser-quantum;
  inherit (lib) mapAttrsToList mkDefault mkEnableOption mkIf mkOption types;
  yamlFormat = pkgs.formats.yaml {};
  configFile = yamlFormat.generate "config.yaml" cfg.settings;
in {
  options.services.filebrowser-quantum = {
    enable = mkEnableOption "FileBrowser Quantum";

    package = lib.mkPackageOption pkgs "filebrowser-quantum" {};

    host = mkOption {
      type = types.str;
      default = "127.0.0.1";
      description = "Host address to bind on.";
    };

    port = mkOption {
      type = types.port;
      default = 18281;
      description = "Port for FileBrowser Quantum to listen on.";
    };

    user = mkOption {
      type = types.str;
      default = "filebrowser-quantum";
      description = "User account under which FileBrowser Quantum runs.";
    };

    group = mkOption {
      type = types.str;
      default = "nas";
      description = "Group under which FileBrowser Quantum runs.";
    };

    stateDir = mkOption {
      type = types.path;
      default = "/var/lib/filebrowser-quantum";
      description = "Directory for database and cache.";
    };

    storage = mkOption {
      type = types.attrsOf types.path;
      default = {
        nas = "/mnt/nas";
      };
      description = "Mapping of source names to local directory paths.";
    };

    settings = mkOption {
      type = yamlFormat.type;
      default = {};
      description = "Configuration written to config.yaml.";
    };

    caddy = {
      enable =
        mkEnableOption "Caddy reverse proxy for FileBrowser Quantum"
        // {
          default = true;
        };

      domain = mkOption {
        type = types.str;
        default = "files.lingshin.top";
        description = "Domain name served by Caddy.";
      };
    };
  };

  config = mkIf cfg.enable {
    services.filebrowser-quantum.settings = {
      server = {
        sources = mkDefault (
          mapAttrsToList (name: path: {
            inherit name path;
          })
          cfg.storage
        );
      };
      http = {
        port = mkDefault cfg.port;
        listen = mkDefault cfg.host;
      };
    };
    users.users.${cfg.user} = {
      isSystemUser = true;
      inherit (cfg) group;
      home = cfg.stateDir;
    };

    users.groups.${cfg.group} = {};

    systemd.services.filebrowser-quantum = {
      description = "FileBrowser Quantum";
      after = ["network.target"];
      wantedBy = ["multi-user.target"];

      environment = {
        FILEBROWSER_CONFIG = "${configFile}";
        FILEBROWSER_DATABASE_PATH = "${cfg.stateDir}/filebrowser.sqlite";
      };

      serviceConfig = {
        ExecStart = "${lib.getExe cfg.package}";
        User = cfg.user;
        Group = cfg.group;
        StateDirectory = baseNameOf cfg.stateDir;
        WorkingDirectory = cfg.stateDir;
        Restart = "on-failure";
      };
    };

    systemd.tmpfiles.rules =
      mapAttrsToList (_name: path: "d ${path} 2775 ${cfg.user} ${cfg.group} -")
      cfg.storage;

    services.caddy.virtualHosts.${cfg.caddy.domain} = mkIf cfg.caddy.enable {
      extraConfig = ''
        reverse_proxy ${cfg.host}:${toString cfg.port}
      '';
    };
  };
}
