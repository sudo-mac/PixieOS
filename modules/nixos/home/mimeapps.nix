{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
{
  # NOT USED: no default.nix imports this file. The real default-browser setting is in
  # modules/shared/home/firefox.nix (librewolf.desktop). Kept only as history (Dec 1, 2026).
  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = [ "firefox.desktop" ];
      "application/xhtml+xml" = [ "firefox.desktop" ];
      "application/x-www-browser" = [ "firefox.desktop" ];
      "x-scheme-handler/http" = [ "firefox.desktop" ];
      "x-scheme-handler/https" = [ "firefox.desktop" ];
      "x-scheme-handler/about" = [ "firefox.desktop" ];
      "x-scheme-handler/unknown" = [ "firefox.desktop" ];
    };
  };
}
