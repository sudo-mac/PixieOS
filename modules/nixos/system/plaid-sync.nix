{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
{
  options.alienix.system.plaid-sync.enable =
    mkEnableOption "Plaid pull of bank and card transactions (every 2 hours, 7 AM – 11 PM)";

  # Pulls bank and card transactions through Plaid's free Trial plan (read-only)
  # into a vault note (plus card balances only, for the shared vault's dashboard)
  # and, while the external drive is plugged in, one CSV per account per year on it.
  # Code: ~/Projects/plaid-sync. Secrets: ~/.config/plaid-sync (`plaid-login`).
  config = mkIf config.alienix.system.plaid-sync.enable {
    systemd.services.plaid-sync = {
      description = "Pull bank and card transactions from Plaid";
      after = [
        "network-online.target"
        "mnt-e\\x2dGarage.mount"
      ];
      wants = [ "network-online.target" ];
      wantedBy = [ "mnt-e\\x2dGarage.mount" ]; # also run right after the drive is plugged in
      environment.SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
      serviceConfig = {
        Type = "oneshot";
        User = "dex";
        Group = "users";
        ExecStart = "${pkgs.python3}/bin/python3 -I /home/dex/Projects/plaid-sync/plaid_sync.py";
        TimeoutStartSec = "10min";

        # Read-only everywhere, except the two vaults, its own data and the drive (if it's in).
        ProtectSystem = "strict";
        ProtectHome = "read-only";
        ReadWritePaths = [
          "/home/dex/LifeVault"
          "/home/dex/OurVault"
          "-/home/dex/.config/plaid-sync"
          "-/mnt/e-Garage"
        ];
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };

    systemd.timers.plaid-sync = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        # every 2 hours from 7 AM to 11 PM (was once a day at 7:00 until Dec 7, 2026: Capital One lagged its app)
        OnCalendar = "*-*-* 07..23/2:00";
        RandomizedDelaySec = "5min";
        Persistent = true; # catch up after the laptop was asleep or off
      };
    };

    # Ashley's own Plaid account (Dec 7, 2026): separate keys, banks and data in ~/.config/plaid-sync-ashley.
    # It only writes her feed (her dashboard reads it): no vault notes, no e-Garage CSVs. Nothing to do until
    # she connects a bank from her dashboard's Bank card.
    systemd.services.plaid-sync-ashley = {
      description = "Pull Ashley's bank data from her own Plaid account";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      environment.SSL_CERT_FILE = "/etc/ssl/certs/ca-certificates.crt";
      serviceConfig = {
        Type = "oneshot";
        User = "dex";
        Group = "users";
        ExecStart = "${pkgs.python3}/bin/python3 -I /home/dex/Projects/plaid-sync/plaid_sync.py --who ashley";
        TimeoutStartSec = "10min";
        ProtectSystem = "strict";
        ProtectHome = "read-only";
        ReadWritePaths = [ "-/home/dex/.config/plaid-sync-ashley" ];
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };

    systemd.timers.plaid-sync-ashley = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        # every 2 hours from 7 AM to 11 PM (was once a day at 7:00 until Dec 7, 2026: Capital One lagged its app)
        OnCalendar = "*-*-* 07..23/2:00";
        RandomizedDelaySec = "5min";
        Persistent = true; # catch up after the laptop was asleep or off
      };
    };
  };
}
