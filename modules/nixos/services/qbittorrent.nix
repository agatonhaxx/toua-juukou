{
  config,
  lib,
  ...
}:
let
  inherit (import ../../shared/lib.nix { inherit lib; }) mkDataService;

  cfg = config.toua.services.qbittorrent;
in
mkDataService {
  inherit config;

  name = "qbittorrent";
  port = 8080;

  # Spelled out because the service capitalises the B.
  dataDir = "/var/lib/qBittorrent";
  dataDirDescription = "Profile directory; the configuration goes in `<dataDir>/qBittorrent`.";

  extraOptions = {
    torrentingPort = lib.mkOption {
      type = lib.types.port;
      default = 6881;
      description = "Port qBittorrent accepts incoming BitTorrent connections on.";
    };
  };

  serviceConfig = {
    profileDir = cfg.dataDir;
    webuiPort = cfg.port;
    torrentingPort = cfg.torrentingPort;
    openFirewall = true;

    # Empty on purpose: setting it makes the module rewrite `qBittorrent.conf`
    # on every start, discarding what the WebUI saved.
    serverConfig = { };
  };

  extraConfig = {
    # The shared download tree keeps group write access; the module has no option
    # for the umask, so the unit is reached directly.
    systemd.services.qbittorrent.serviceConfig.UMask = "002";

    # DHT and µTP traffic is UDP; the upstream module opens only the torrenting
    # port, and only over TCP.
    networking.firewall.allowedUDPPorts = [ cfg.torrentingPort ];

    users.users.qbittorrent.extraGroups = [ "media" ];
  };
}
