{
  config,
  lib,
  ...
}:
let
  inherit (import ../../shared/lib.nix { inherit lib; }) mkDataService;

  cfg = config.toua.services.music;
in
mkDataService {
  inherit config;

  name = "music";
  service = "navidrome";
  port = 4533;

  dataDirDescription = "Directory for Navidrome's database, with its cache below it.";

  extraOptions = {
    musicDir = lib.mkOption {
      type = lib.types.path;
      default = "${cfg.dataDir}/music";
      description = "Root of the music library to scan.";
    };
  };

  serviceConfig = {
    openFirewall = true;

    # The module binds all three folders into the unit itself and leaves an
    # existing music directory alone, which is what a shared library wants.
    settings = {
      Address = cfg.host;
      Port = cfg.port;
      DataFolder = cfg.dataDir;
      CacheFolder = "${cfg.dataDir}/cache";
      MusicFolder = cfg.musicDir;
    };
  };

  extraConfig = {
    # The music library is part of the host's shared media tree, so it is
    # group-owned rather than Navidrome's own.
    users.users.navidrome.extraGroups = [ "media" ];
  };
}
