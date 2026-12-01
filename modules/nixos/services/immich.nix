{
  config,
  lib,
  ...
}:
let
  inherit (import ../../shared/lib.nix { inherit lib; }) mkDataService;

  cfg = config.toua.services.pics;
in
mkDataService {
  inherit config;

  name = "pics";
  service = "immich";
  port = 2283;

  dataDirDescription = ''
    Original uploads and everything derived from them. The database is in
    PostgreSQL, the model cache in the unit's `CacheDirectory`.
  '';

  serviceConfig = {
    host = cfg.host;
    port = cfg.port;
    mediaLocation = cfg.dataDir;
    openFirewall = true;
  };

  extraConfig = {
    # The module only fixes the mode of an existing media location, so the
    # directory itself is created here with the mode it enforces.
    systemd.tmpfiles.settings."10-immich" = {
      "${cfg.dataDir}"."d" = {
        user = config.services.immich.user;
        group = config.services.immich.group;
        mode = "0700";
      };
    };

    # Not needed for its own library, which it owns; it is what lets immich read
    # the shared libraries as external libraries.
    users.users.immich.extraGroups = [ "media" ];
  };
}
