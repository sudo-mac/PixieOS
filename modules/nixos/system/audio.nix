{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # jack.enable removed Dec 15, 2026 (deprecated: it put LD_LIBRARY_PATH on every program).
    # Ardour gets JACK through the pw-jack wrapper instead (modules/nixos/system/default.nix).
    wireplumber.enable = true;
  };

  environment.systemPackages = with pkgs; [
    pavucontrol
    paprefs
  ];
}
