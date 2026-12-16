{
  pkgs,
  lib,
  config,
  inputs,
  ...
}:
with lib;
{
  options = {
    alienix.home.firefox.enable = mkEnableOption "Enable and Configure Firefox";
  };

  config = mkMerge [
    (mkIf config.alienix.home.firefox.enable {
      programs.librewolf = {
        enable = true;
        profiles = {
          default = {
            isDefault = true;
            name = "default";
            # Dark everywhere (Dec 1, 2026). Both themes (kimberly, cybergirl) are dark.
            # 0 = dark, 1 = light, 2 = follow the system. These used to be 1, which told
            # every website "I prefer light", so sites with a dark mode still showed light.
            settings = {
              "browser.theme.content-theme" = 0; # what websites are told (prefers-color-scheme)
              "browser.theme.toolbar-theme" = 0; # the browser's own toolbars and menus
              "layout.css.prefers-color-scheme.content-override" = 0; # same, the setting Settings > General > Website appearance writes
              "ui.systemUsesDarkTheme" = 1; # treat the desktop as dark even if the portal says nothing
              # LibreWolf's resistFingerprinting stays on (Matthew, Dec 2, 2026: more private).
              # Except on eBay (Dec 14, 2026): fingerprinting protection scrambles what a site reads
              # back from a canvas, and eBay's photo uploader shrinks photos on a canvas, so every
              # uploaded photo came out as one solid colour. He's signed in there anyway.
              "privacy.fingerprintingProtection.granularOverrides" = ''[{"firstPartyDomain":"ebay.com","overrides":"-AllTargets"}]'';
            };

            bookmarks = {
              force = true;
              settings = [
                {
                  name = "Gmail";
                  tags = [ "Email" ];
                  keyword = "gmail";
                  url = "https://mail.google.com/";
                }
                {
                  name = "Google Drive";
                  tags = [ "Cloud" ];
                  keyword = "drive";
                  url = "https://drive.google.com/";
                }
                {
                  name = "Ebay";
                  tags = [ "Shopping" ];
                  keyword = "drive";
                  url = "https://www.ebay.com/";
                }
                {
                  name = "Claude";
                  tags = [ "Artificial Intelligence" ];
                  keyword = "GPT";
                  url = "https://claude.ai/";
                }
                {
                  name = "GitHub";
                  tags = [ "Development" ];
                  keyword = "Git";
                  url = "https://github.com/";
                }
                {
                  toolbar = true;
                  bookmarks = [
                    {
                      name = "Proton";
                      tags = [ "Email" ];
                      keyword = "proton";
                      url = "https://proton.me/mail";
                    }
                    {
                      name = "Gmail";
                      tags = [ "Email" ];
                      keyword = "gmail";
                      url = "https://mail.google.com/";
                    }
                    {
                      name = "Google Drive";
                      tags = [ "Cloud" ];
                      keyword = "drive";
                      url = "https://drive.google.com/";
                    }
                    {
                      name = "Ebay";
                      tags = [ "Shopping" ];
                      keyword = "drive";
                      url = "https://www.ebay.com/";
                    }
                    {
                      name = "Claude";
                      tags = [ "Artificial Intelligence" ];
                      keyword = "GPT";
                      url = "https://claude.ai/";
                    }
                    {
                      name = "GitHub";
                      tags = [ "Development" ];
                      keyword = "Git";
                      url = "https://github.com/";
                    }
                  ];
                }
              ];
            };
            extensions.packages = with inputs.firefox-addons.packages.${pkgs.stdenv.hostPlatform.system}; [
              sponsorblock
              bitwarden
            ];
          };
        };
      };
      stylix.targets.librewolf.profileNames = [ "default" ];
    })

    # The default browser. On alienix "Firefox" is LibreWolf (programs.librewolf above), whose
    # launcher is librewolf.desktop. This used to name firefox.desktop, which doesn't exist here,
    # so links opened from other apps (Discord, VSCodium, the terminal) had no browser to go to.
    (mkIf (config.alienix.home.firefox.enable && pkgs.stdenv.hostPlatform.isLinux) {
      xdg.mimeApps = {
        enable = true;
        defaultApplications = {
          "text/html" = [ "librewolf.desktop" ];
          "application/xhtml+xml" = [ "librewolf.desktop" ];
          "application/x-www-browser" = [ "librewolf.desktop" ];
          "x-scheme-handler/http" = [ "librewolf.desktop" ];
          "x-scheme-handler/https" = [ "librewolf.desktop" ];
          "x-scheme-handler/about" = [ "librewolf.desktop" ];
          "x-scheme-handler/unknown" = [ "librewolf.desktop" ];
        };
      };
      # For terminal programs that read $BROWSER instead of asking xdg-open.
      home.sessionVariables.BROWSER = "librewolf";
    })
  ];
}
