{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./users.nix
    ./bitwarden.nix
    ./nvidia.nix
    ./time-and-date.nix
    ./nextcloud.nix
    ./syncthing.nix
    ./vault-dashboard.nix
    ./blockboard.nix
    ./ebay-sync.nix
    ./plaid-sync.nix
    ./radicale.nix
    ./sf6-sync.nix
    ./vault-backup.nix
    ./audio.nix
    ./graphics.nix
    ./gaming.nix
    ./minecraft
    ./roblox.nix
    ./asus.nix
    ./bootloader.nix
    ./greeter/regreet.nix
    ./virtualisation.nix
    ./libreoffice.nix
    ./qflipper.nix
    ./screen.nix
    ./rustdesk.nix
    ./rustdesk-secrets.nix
    ./pokemmo.nix
    ./hyprland
  ];

  # Enabling Flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable Razer peripherals
  hardware.openrazer.enable = true;

  # Enable USBmuxd
  services.usbmuxd.enable = true;

  # Enable networking
  networking.networkmanager = {
    enable = true;
  };

  # Enable Bluetooth
  services.blueman.enable = true;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        AutoEnable = true;
        FastConnectable = true;
        # Start the adapter bondable. Without this, a session tool that
        # flips Pairable off leaves it off (bluetoothd persists adapter
        # state), and the kernel then refuses to create a bond: a
        # DualSense "connects" but never gets an HID device, so no game
        # or Steam ever sees a gamepad.
        AlwaysPairable = true;

        # bluez publishes a connected device's charge level on its
        # Battery1 interface, which sits behind this flag. Without it
        # the bar's bluetooth tooltip can name a connected DualSense
        # or a pair of headphones but never say what is left in it.
        Experimental = true;
      };
    };
  };

  # Enable Flatpak
  services.flatpak.enable = true;

  #Enable Zsh System-wide
  programs.zsh.enable = true;

  # Force Plasma SSh Keypass Instead of GNOME
  programs.ssh.askPassword = "";

  services.gnome.gcr-ssh-agent.enable = false;

  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  hardware.sensor.iio.enable = true;

  environment.systemPackages = with pkgs; [
    appimage-run
    # Ardour (audio recording / editing), started through PipeWire's pw-jack so it gets JACK
    # without the deprecated services.pipewire.jack.enable (Dec 15, 2026). Every ardour9*
    # command, and so the app launcher (Exec=ardour9), runs through the wrapper.
    (symlinkJoin {
      name = "ardour-pw-jack";
      paths = [ ardour ];
      nativeBuildInputs = [ makeWrapper ];
      postBuild = ''
        for f in $out/bin/ardour9*; do
          target=$(readlink -f "$f")
          rm "$f"
          makeWrapper ${pipewire.jack}/bin/pw-jack "$f" --add-flags "$target"
        done
      '';
    })
    bat
    brightnessctl
    curl
    exfatprogs
    fastfetch
    freecad
    gimp
    git
    git-lfs
    godot
    gparted
    grim
    gzip
    inkscape
    inputs.iio-hyprland.packages.${pkgs.stdenv.hostPlatform.system}.default
    jq
    kdePackages.ark
    kdePackages.dolphin
    kdePackages.kdenlive # video editor
    libimobiledevice
    lolcat
    networkmanagerapplet
    nh
    nix-output-monitor
    onefetch
    openrazer-daemon
    orca-slicer
    p7zip
    polychromatic
    razer-cli
    ripgrep
    scrcpy
    slurp
    superfile
    tigervnc
    tree
    unzip
    weathr
    wget
    zip

    # Wine Packages
    winePackages.full
    winetricks
  ];

  boot.kernelModules = [
    "usbnet"
    "cdc_ether"
  ];

  # NixOS Version
  system.stateVersion = "26.11"; # Did you read the comment?
}
