{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  # The three home dashboards, from one app (~/Projects/home-dashboards, `run.py --site <name>`).
  # Since Dec 1, 2026 they keep their own data in a SQLite database
  # (~/Projects/home-dashboards/data/home.db) and no longer read the Obsidian vaults.
  # Live numbers come from the eBay, Plaid and SF6 syncs' JSON feeds (~/.config/*-sync/feed.json).
  # They only answer home-network IPs. Each can change the shared database and nothing else.
  dir = "/home/dex/Projects/home-dashboards";
  mkDashboard =
    {
      description,
      site,
      port,
      extraRW ? [ ],
    }:
    {
      inherit description;
      wantedBy = [ "multi-user.target" ];
      after = [ "network.target" ];
      path = [ pkgs.git ]; # the System tab lists the latest /etc/nixos commits
      environment.PYTHONDONTWRITEBYTECODE = "1";
      serviceConfig = {
        User = "dex";
        Group = "users";
        WorkingDirectory = dir;
        ExecStart = "${pkgs.python3}/bin/python3 -I ${dir}/run.py --site ${site} --port ${toString port}";
        Restart = "always";
        RestartSec = 5;

        # Read-only everywhere, except the dashboards' own data folder.
        ProtectSystem = "strict";
        ProtectHome = "read-only";
        ReadWritePaths = [ "${dir}/data" ] ++ extraRW;
        PrivateTmp = true;
        NoNewPrivileges = true;
      };
    };
in
{
  options = {
    alienix.system.vault-dashboard.enable = mkEnableOption "Enable Mashley's Dashboard (the TV, port 8088)";
    alienix.system.lifevault-dashboard.enable = mkEnableOption "Enable Matthew's dashboard (port 8090)";
    alienix.system.ashley-dashboard.enable = mkEnableOption "Enable Ashley's dashboard (port 8092)";
    alienix.system.fighting-dashboard.enable = mkEnableOption "Enable the Fighting dashboard (port 8096)";
  };

  # For any browser on the home network:
  #   Matthew's dashboard: calm, made for the tablet.    http://alienix:8090
  #   Mashley's Dashboard: neon, made for the TV remote. http://alienix:8088
  #   Ashley's dashboard: soft, no lock.                 http://alienix:8092
  #   Fighting: SF6 stats + fighting to-dos (calm).     http://alienix:8096 (off Matthew's dashboard since Dec 9, 2026)
  # (The option and service names are the old ones, kept so nothing else has to change.)
  config = mkMerge [
    (mkIf config.alienix.system.vault-dashboard.enable {
      systemd.services.vault-dashboard = mkDashboard {
        description = "Mashley's Dashboard";
        site = "mashley";
        port = 8088;
      };
      networking.firewall.allowedTCPPorts = [ 8088 ];
    })

    (mkIf config.alienix.system.lifevault-dashboard.enable {
      systemd.services.lifevault-dashboard = mkDashboard {
        description = "Matthew's dashboard";
        site = "lifevault";
        port = 8090;
      };
      networking.firewall.allowedTCPPorts = [ 8090 ];
    })

    (mkIf config.alienix.system.ashley-dashboard.enable {
      systemd.services.ashley-dashboard = mkDashboard {
        description = "Ashley's dashboard";
        site = "ashley";
        port = 8092;
        # Dec 7, 2026: her own Plaid account (keys + banks), connected from her dashboard's Bank card.
        extraRW = [ "-/home/dex/.config/plaid-sync-ashley" ];
      };
      networking.firewall.allowedTCPPorts = [ 8092 ];
    })

    (mkIf config.alienix.system.fighting-dashboard.enable {
      systemd.services.fighting-dashboard = mkDashboard {
        description = "Fighting dashboard";
        site = "fighting";
        port = 8096;
      };
      networking.firewall.allowedTCPPorts = [ 8096 ];
    })
  ];
}
