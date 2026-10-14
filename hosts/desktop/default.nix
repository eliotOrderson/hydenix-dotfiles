# This machine evaluates configuration.nix as the LAN cache and build server.
{
  inputs,
  config,
  ...
}:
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

  # RTX 2080 Ti, so the open modules are not an option (hardware.nvidia.open stays false).
  #
  # hydenix picks linuxPackages_zen, which is on 7.2.x, and the stable driver there is 595.71.05.
  # That one still calls strncpy, which 7.2 removed, so its kernel module fails to compile with
  # "implicit declaration of function 'strncpy'". 580.178.04 does build against 7.2 and supports
  # Turing, so pinning the driver keeps the kernel hydenix chose rather than the other way round.
  # Drop this once a driver newer than 595 builds against the kernel of the day.
  hardware.nvidia.package = config.boot.kernelPackages.nvidiaPackages.legacy_580;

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
