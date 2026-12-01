{
  config,
  lib,
  pkgs,
  ...
}:
let
  associations = lib.genAttrs [
    "text/html"
    "application/pdf"
    "x-www-browser"
    "x-scheme-handler/http"
    "x-scheme-handler/https"
    "x-scheme-handler/ftp"
    "x-scheme-handler/about"
    "x-scheme-handler/unknown"
  ] (_: "chromium-browser.desktop");
in
{
  programs.chromium = {
    enable = lib.mkDefault config.toua.programs.chromium.enable;
    # Chromium's Nix package is Linux-only; Darwin uses the native cask.
    package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
  };

  xdg.mimeApps = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux && config.programs.chromium.enable) {
    enable = true;
    associations.added = associations;
    # Firefox is the default browser where it is enabled; Chromium stays a
    # registered handler for those types and keeps PDFs.
    defaultApplications = lib.mkMerge [
      (lib.mkIf (!config.programs.firefox.enable) associations)
      (lib.mkIf config.programs.firefox.enable {
        "application/pdf" = associations."application/pdf";
      })
    ];
  };
}
