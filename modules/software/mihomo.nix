{
  pkgs,
  config,
  lib,
  ...
}: {
  options.features.mihomo.enable = lib.mkEnableOption "allow mihomo TUN";
  config = lib.mkIf config.features.mihomo.enable {
    networking.firewall.trustedInterfaces = ["mihomo"];
    security.wrappers.mihomo = {
      owner = "root";
      group = "root";
      capabilities = "cap_net_admin,cap_net_bind_service+ep";
      source = "${pkgs.mihomo}/bin/mihomo";
    };
  };
}
