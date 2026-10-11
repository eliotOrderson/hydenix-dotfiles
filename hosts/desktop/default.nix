# This machine evaluates configuration.nix as the LAN cache and build server.
{ inputs, ... }:
{
  imports = [
    ../../configuration.nix
    ./hardware-configuration.nix

    # Hardware profile: AMD CPU (Ryzen 7 9700X), NVIDIA GPU, NVMe SSD.
    inputs.nixos-hardware.nixosModules.common-cpu-amd
    inputs.nixos-hardware.nixosModules.common-gpu-nvidia
    inputs.nixos-hardware.nixosModules.common-pc-ssd
  ];

  hydenix.hostname = "hydenix";

  # Phones share the wired uplink through this access point. The passphrase is
  # in the clear so it is rotated by editing this file rather than by dropping
  # an untracked secret somewhere; it unlocks a hotspot and nothing else.
  hydenix.wifiHotspot = {
    enable = true;
    autostart = true; # manual: nmcli connection up hydenix-hotspot
    ssid = "hydenix-wifi";
    password = "12345678";
    interface = "wlp7s0";
  };
}
