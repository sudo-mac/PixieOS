{
  alienix.theme.name = "kimberly";

  alienix.system = {
    asus.enable = true;
    graphics.nvidia.enable = true;
    hyprland.enable = true;

    # The login screen lives on the laptop panel, whatever else is plugged in.
    # Same output monitors.lua puts at 0x0.
    greeter.output = "eDP-1";

    ssh.enable = true;
    virtualisation.enable = true;
    libreoffice.enable = true;
    nextcloud.enable = false;
    syncthing.enable = true; # OurVault (shared) + AshleyVault (hers), synced with Ashley's PC
    vault-dashboard.enable = true; # Mashley's Dashboard (OurVault): http://alienix:8088
    lifevault-dashboard.enable = true; # LifeVault dashboard: http://alienix:8090
    ashley-dashboard.enable = true; # Ashley's dashboard (AshleyVault): http://alienix:8092
    fighting-dashboard.enable = true; # Fighting dashboard (SF6 + fighting to-dos): http://alienix:8096
    blockboard.enable = true; # Blockboard, my Blocks app (~/Projects/Blockboard): http://alienix:8094
    vault-backup.enable = true; # hourly copy of the 3 vaults to e-Garage/Backups/Vaults
    ebay-sync.enable = true; # hourly eBay numbers into LifeVault + OurVault (~/Projects/ebay-sync)
    plaid-sync.enable = true; # bank/card balances + transactions via Plaid every 2 hours (~/Projects/plaid-sync)
    radicale.enable = true; # the shared calendar (CalDAV) for the 3 dashboards and our phones: http://alienix:5232
    sf6-sync.enable = true; # hourly SF6 stats from Buckler into LifeVault (~/Projects/sf6-sync)
    ssd.enable = true;

    gaming = {
      enable = true;

      minecraft = {
        enable = true;
        servers.fabric-1_21_1.enable = false;
      };
    };
  };
}
