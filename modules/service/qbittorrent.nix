{pkgs, ...}: {
  services.qbittorrent = {
    package = pkgs.qbittorrent-enhanced-nox;
    serverConfig = {
      Preferences.WebUI = {
        Address = "0.0.0.0";
        LocalHostAuth = false;
      };
    };
  };
}
