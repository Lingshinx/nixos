{
  services.qbittorrent = {
    serverConfig = {
      Preferences.WebUI = {
        Address = "127.0.0.1";
        LocalHostAuth = false;
      };
    };
  };
}
