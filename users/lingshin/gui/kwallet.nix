{pkgs, ...}: {
  systemd.user.services.pam-kwallet-init = {
    Unit = {
      Description = "Unlock KWallet from PAM credentials";
      After = ["graphical-session.target"];
    };

    Service = {
      ExecStart = "${pkgs.kdePackages.kwallet-pam}/libexec/pam_kwallet_init";
      Slice = "background.slice";
      Restart = "no";
    };

    Install = {
      WantedBy = ["graphical-session.target"];
    };
  };
}
