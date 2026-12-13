{
  inputs,
  lib,
  config,
  ...
}:
let
  inherit (lib)
    mkEnableOption
    mkOption
    mkIf
    types
    ;
  inherit (types) str;
in
{
  options.features.nixpkgs = {
    enable = mkEnableOption "";
    path = mkOption {
      type = str;
      default = "/etc/nixpkgs";
      description = "Where to locate nixpkgs";
    };
  };
  config =
    let
      cfg = config.features.nixpkgs;
    in
    mkIf cfg.enable {
      systemd.tmpfiles.rules = [
        "d ${cfg.path} 0755 root root -"
      ];

      systemd.mounts = [
        {
          what = "${inputs.nixpkgs}";
          where = cfg.path;
          type = "none";
          options = "bind,ro";
          wantedBy = [ "local-fs.target" ];
          after = [ "systemd-tmpfiles-setup.service" ];
          unitConfig.X-Restart-Triggers = [ "${inputs.nixpkgs}" ];
        }
      ];
    };
}
