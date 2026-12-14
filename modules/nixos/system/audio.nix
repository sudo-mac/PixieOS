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
    jack.enable = true; # JACK through PipeWire, for Ardour (Dec 14, 2026)
    wireplumber.enable = true;
  };

  environment.systemPackages = with pkgs; [
    pavucontrol
    paprefs
  ];
}
