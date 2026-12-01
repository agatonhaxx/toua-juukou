{
  lib,
  config,
  pkgs,
  ...
}:
let
  associations = lib.genAttrs [
    "text/html"
    "x-www-browser"
    "x-scheme-handler/http"
    "x-scheme-handler/https"
    "x-scheme-handler/ftp"
    "x-scheme-handler/about"
    "x-scheme-handler/unknown"
  ] (_: "firefox.desktop");
in
{
  programs.firefox = {
    enable = lib.mkDefault config.toua.programs.firefox.enable;
    # The native application is installed through Homebrew on Darwin.
    package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
  };

  xdg.mimeApps = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux && config.programs.firefox.enable) {
    enable = true;
    associations.added = associations;
    defaultApplications = associations;
  };
}
