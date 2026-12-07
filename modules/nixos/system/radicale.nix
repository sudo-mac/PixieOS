{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  # The shared calendar (Dec 7, 2026): Radicale, an open-source CalDAV server (GPL-3.0). All three dashboards
  # read and write it (~/Projects/home-dashboards/hd/caldav.py), and phones can sync it too: DAVx⁵ + Fossify
  # Calendar on Android (F-Droid), Settings → Calendar → Accounts → Add CalDAV on the iPhone.
  #   https://alienix:5232   (home network only; https with alienix's own certificate since Dec 7, 2026)
  # Accounts (htpasswd, bcrypt) are in ~/.config/radicale/users, so they can be set without sudo:
  #   home        the phones' login; Matthew sets its password himself:
  #               nix shell nixpkgs#apacheHttpd -c htpasswd -B ~/.config/radicale/users home
  #   dashboards  the dashboards' own login (password in ~/.config/home-dashboards/radicale, chmod 600)
  # Calendars: /home/matthew/, /home/ashley/, /home/ours/ (everyone may read and change all three; Ashley OK'd
  # sharing everything, Dec 1). The files live in ~/.local/share/radicale/collections (backed up by vault-backup).
  port = 5232;
  home = "/home/dex";
  rights = pkgs.writeText "radicale-rights" ''
    # Both logins may use the shared "home" calendars; nothing else exists.
    [home]
    user: home|dashboards
    collection: home(/.*)?
    permissions: RWrw

    [root]
    user: .+
    collection:
    permissions: R
  '';
  conf = pkgs.writeText "radicale.conf" ''
    [server]
    hosts = 0.0.0.0:${toString port}, [::]:${toString port}
    # https (Dec 7, 2026): iPhones won't send a password over plain http. alienix's own home CA
    # (~/.config/radicale/tls/ca.pem, installed + trusted on each phone) signed this server certificate.
    ssl = True
    certificate = ${home}/.config/radicale/tls/cert.pem
    key = ${home}/.config/radicale/tls/key.pem

    [auth]
    type = htpasswd
    htpasswd_filename = ${home}/.config/radicale/users
    htpasswd_encryption = bcrypt
    delay = 1

    [rights]
    type = from_file
    file = ${rights}

    [storage]
    filesystem_folder = ${home}/.local/share/radicale/collections

    [logging]
    # Dec 7, 2026: info while setting up the iPhone; set back to warning after (no comments on a setting line: Radicale rejects them)
    level = info
  '';
in
{
  options.alienix.system.radicale.enable =
    mkEnableOption "Radicale, the shared calendar for the dashboards and phones (port 5232)";

  config = mkIf config.alienix.system.radicale.enable {
    systemd.services.radicale-home = {
      description = "Radicale shared calendar (CalDAV)";
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      serviceConfig = {
        User = "dex";
        Group = "users";
        ExecStart = "${pkgs.radicale}/bin/radicale --config ${conf}";
        Restart = "always";
        RestartSec = 5;

        # Read-only everywhere except its own calendar files.
        ProtectSystem = "strict";
        ProtectHome = "read-only";
        ReadWritePaths = [
          "-${home}/.local/share/radicale" # made by Claude, Dec 7, 2026 (mkdir -p if it's ever gone)
        ];
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };

    # The dashboards' firewall rule pattern: the port is open, and Radicale asks for a login. The router
    # doesn't forward it, so only the home network reaches it.
    networking.firewall.allowedTCPPorts = [ port ];
  };
}
