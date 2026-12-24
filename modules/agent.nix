{
  pkgs,
  lib,
  config,
  ...
}: let
  inherit
    (lib)
    mkEnableOption
    mkOption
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
    attrsOf
    submodule
    ;
  enabledAgents = filterAttrs (_: cfg: cfg.enable) config.features.agents;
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
          };
        }
      )
    );
  };

  config = {
    users.users =
      enabledAgents
      |> mapAttrs (
        name: cfg: {
          isSystemUser = true;
          shell = pkgs.bashInteractive;
          group = "agent";
          inherit (cfg) home;
          homeMode = "2770";
          createHome = true;
          linger = true;
        }
      );

    users.groups.agent.members = enabledAgents |> mapAttrsToList (_: cfg: cfg.ministers) |> concatLists;
  };
}
