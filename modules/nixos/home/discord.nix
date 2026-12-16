# Discord via Nixcord: the official Discord app (plain: Vencord is NOT on for it) plus Vesktop
# (Discord with Vencord built in). Two apps = two separate logins, so both accounts stay signed in
# at once (Dec 15, 2026): SpooferDex business in the plain Discord app (no mods, nothing against
# Discord's rules), personal in Vesktop with the plugins below.
# Wiki: LifeVault/10 - NixOS System/Modules/discord.md
{
  programs.nixcord = {
    enable = true; # installs the official Discord app (plain)
    vesktop.enable = true;
    discord.silenceNoModClientWarning = true;
    config = {
      # Vencord settings: used by Vesktop.
      frameless = true;
      # Dec 15, 2026: the example's placeholder CSS and theme link removed; these five turned on.
      plugins = {
        translate.enable = true; # translate any message (handy for Spanish-speaking buyers)
        clearUrls.enable = true; # strip tracking junk from links you send
        noTrack.enable = true; # block Discord's analytics and crash reporting
        silentTyping.enable = true; # hide "typing…" while you write
        readAllNotificationsButton.enable = true; # mark every server read in one click
      };
    };
  };
  nixpkgs.config.allowUnfree = true;
}
