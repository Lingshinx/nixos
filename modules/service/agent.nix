{
  pkgs,
  lib,
  config,
  ...
}: let
  inherit
    (lib)
    mkEnableOption
    mkDefault
    mkOption
    mkMerge
    types
    mapAttrs
    filterAttrs
    mapAttrsToList
    concatLists
    ;
  inherit
    (types)
    listOf
    str
    attrs
    attrsOf
    submodule
    ;
  enabledAgents = filterAttrs (_: agent: agent.enable) config.features.agents;
in {
  options.features.agents = mkOption {
    default = {};
    description = "Enabled AI agent user accounts.";
    type = attrsOf (
      submodule (
        {name, ...}: {
          options = {
            enable = mkEnableOption "agent ${name}";
            home = mkOption {
              type = str;
              default = "/var/lib/agents/${name}";
              description = "Home directory for agent ${name}.";
            };
            ministers = mkOption {
              type = listOf str;
              default = [];
              description = "extra members in agent groups";
            };
            user = mkOption {
              type = attrs;
              default = {};
              description = "user option mapped to users.users.<name>";
            };
          };
        }
      )
    );
  };

  config = {
    users.users =
      enabledAgents
      |> mapAttrs (
        name: cfg:
          mkMerge [
            {
              isSystemUser = true;
              shell = mkDefault pkgs.bashInteractive;
              group = "agent";
              inherit (cfg) home;
              homeMode = mkDefault "2770";
              createHome = true;
              linger = true;
            }
            cfg.user
          ]
      );

    users.groups.agent.members = enabledAgents |> mapAttrsToList (_: cfg: cfg.ministers) |> concatLists;
  };
}
