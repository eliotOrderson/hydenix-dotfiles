{
  config,
  lib,
  ...
}:

let
  cfg = config.hydenix.wifiHotspot;
in
{
  options.hydenix.wifiHotspot = {
    enable = lib.mkEnableOption "a NetworkManager Wi-Fi access point that shares this machine's uplink";

    ssid = lib.mkOption {
      type = lib.types.str;
      description = "SSID the access point broadcasts.";
    };

    password = lib.mkOption {
      type = lib.types.str;
      description = "WPA2 passphrase clients use to join the access point.";
    };

    interface = lib.mkOption {
      type = lib.types.str;
      example = "wlp7s0";
      description = ''
        Wireless interface that hosts the access point. While the access point
        is up, that interface cannot also associate with a Wi-Fi network.
      '';
    };

    autostart = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = ''
        Let NetworkManager bring the access point up on its own whenever the
        interface is available, which is what happens at boot. Set this to
        false to start it by hand instead:

            nmcli connection up hydenix-hotspot
      '';
    };
  };

  config = lib.mkIf cfg.enable {
    # NetworkManager runs its own dnsmasq for every ipv4.method = "shared"
    # connection, and that instance binds the access point address on port 53.
    # mihomo already holds port 53 with its wildcard DNS listener (dns.listen
    # ":53" in the clash-verge configuration), so dnsmasq exits with
    #   failed to create listening socket for 10.42.0.1: Address already in use
    # NetworkManager reports "IP configuration could not be reserved" and tears
    # the access point down. port=0 drops only the DNS half of that dnsmasq:
    # DHCP still runs. dnsmasq reads this directory after the command line, so
    # the override cannot be lost to an argument NetworkManager passes itself.
    #
    # port=0 also removes the resolver clients would otherwise be handed:
    # dnsmasq advertises itself only while its own DNS is up (rfc2131.c:
    # daemon->port == NAMESERVER_PORT), and NetworkManager passes
    # --dhcp-option=option:dns-server only when the profile lists ipv4.dns.
    # A lease without option 6 leaves iOS with nothing to resolve, so it
    # reports "no internet" without sending a single packet. Hand the access
    # point address out here instead: mihomo holds port 53 on it and answers.
    environment.etc."NetworkManager/dnsmasq-shared.d/00-wifi-hotspot.conf".text = ''
      port=0
      dhcp-option=option:dns-server,10.42.0.1
    '';

    # Written to /run/NetworkManager/system-connections on every boot, so the
    # access point survives reinstalls and rebuilds without a GUI visit.
    networking.networkmanager.ensureProfiles.profiles.hydenix-hotspot = {
      connection = {
        id = "hydenix-hotspot";
        type = "wifi";
        "interface-name" = cfg.interface;
        autoconnect = lib.boolToString cfg.autostart;
      };
      wifi = {
        mode = "ap";
        inherit (cfg) ssid;
        band = "a";
      };
      "wifi-security" = {
        key-mgmt = "wpa-psk";
        proto = "rsn";
        pairwise = "ccmp";
        group = "ccmp";
        psk = cfg.password;
      };
      ipv4.method = "shared";
      ipv6.method = "ignore";
    };
  };
}
