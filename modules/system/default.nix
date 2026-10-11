{ pkgs, ... }:
{
  imports = [
    ./openrgb-gigabyteb850m.nix
    ./services.nix
    ./nix-ld.nix
    ./docker.nix
    ./check-hardware.nix
    ./wifi-hotspot.nix
  ];

  hydenix.hardware.openrgb.GigbyteB850.enable = false;

  environment.systemPackages = [
    pkgs.librime-lua
    pkgs.librime-octagram
    pkgs.sops
    pkgs.docker-compose
  ];

}
