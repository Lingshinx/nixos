{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.programs.telinha;
in {
  options.programs.telinha = {
    enable = lib.mkEnableOption "telinha screen sharing";
    package = lib.mkPackageOption pkgs "telinha" {};
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [cfg.package];
  };
}
