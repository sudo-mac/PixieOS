{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
{
  options.alienix.system.sf6-sync.enable =
    mkEnableOption "Hourly Street Fighter 6 stats from Buckler's Boot Camp";

  # Reads my own SF6 battle log and stats from Buckler's Boot Camp (no official
  # API; the page data the website loads) into a LifeVault note. No usernames.
  # Code: ~/Projects/sf6-sync. Cookie: ~/.config/sf6-sync (`sf6-login`).
  config = mkIf config.alienix.system.sf6-sync.enable {
    systemd.services.sf6-sync = {
      description = "Pull SF6 stats from Buckler's Boot Camp";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      environment.SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
      serviceConfig = {
        Type = "oneshot";
        User = "dex";
        Group = "users";
        ExecStart = "${pkgs.python3}/bin/python3 -I /home/dex/Projects/sf6-sync/sf6_sync.py";
        TimeoutStartSec = "5min";

        # Read-only everywhere, except LifeVault and its own data.
        ProtectSystem = "strict";
        ProtectHome = "read-only";
        ReadWritePaths = [
          "/home/dex/LifeVault"
          "-/home/dex/.config/sf6-sync"
        ];
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };

    systemd.timers.sf6-sync = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "hourly";
        RandomizedDelaySec = "10min";
        Persistent = true;
      };
    };
  };
}
