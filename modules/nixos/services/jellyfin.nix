{
  config,
  lib,
  ...
}:
let
  inherit (import ../../shared/lib.nix { inherit lib; }) mkDataService;

  cfg = config.toua.services.jellyfin;
in
mkDataService {
  inherit config;

  name = "jellyfin";
  port = 8096;

  # Reached over the LAN rather than through a proxy, so it listens on every
  # interface.
  host = "0.0.0.0";

  dataDirDescription = "Jellyfin's own files; the upstream module creates and owns its config, log and cache subdirectories.";

  serviceConfig = {
    dataDir = cfg.dataDir;

    # `openFirewall` deliberately stays off: it assumes the default ports,
    # while the port below is the one this configuration was written against.
  };

  extraConfig = {
    # Port and bind address are WebUI settings, so `cfg.port` only records where
    # it is expected to listen; the UDP ports are DLNA discovery for TV clients.
    networking.firewall = {
      allowedTCPPorts = [ cfg.port ];
      allowedUDPPorts = [
        1900
        7359
      ];
    };

    # The libraries live in the host's shared media tree, which is group-owned
    # so that every media service can read it.
    users.users.jellyfin.extraGroups = [ "media" ];
  };
}
