# This machine evaluates configuration.nix as the LAN cache and build client.
{
  inputs,
  config,
  pkgs,
  ...
}:
{
  imports = [
    ../../configuration.nix
    ./hardware-configuration.nix

    # Hardware profile: Intel CPU (i5-8265U) with its UHD 620 driving the panel,
    # NVIDIA MX250 alongside it, NVMe SSD.
    inputs.nixos-hardware.nixosModules.common-cpu-intel
    inputs.nixos-hardware.nixosModules.common-gpu-nvidia
    inputs.nixos-hardware.nixosModules.common-pc-ssd
  ];

  # R580 is the last driver branch for Pascal (MX250). Prefer the frozen legacy
  # branch once nixpkgs ships it; stable is still 580 on the current pin.
  hardware.nvidia.package =
    config.boot.kernelPackages.nvidiaPackages.legacy_580
      or config.boot.kernelPackages.nvidiaPackages.stable;

  hydenix.hostname = "hydenix-laptop";

  home-manager = {
    users = {
      hydenix = {

        # Voice input is only wanted on the desktop; the module defaults to enabled.
        hydenix.hm.inputMethod.voiceInput.enable = false;

        # Godot is only wanted on the desktop; the module defaults to enabled.
        hydenix.hm.packages.godot.enable = false;

        home.packages = [
          (pkgs.writeShellScriptBin "touchpad-toggle" (
            builtins.readFile ../../modules/hm/scripts/touchpad-toggle.sh
          ))
        ];

        # The touchpad keybinds live in modules/hm/config/hypr/laptop.lua, beside the shared Hyprland
        # config, which pulls them in with an optional require so the desktop never misses them.
        #
        # They are linked here rather than in modules/hm/path.nix because a home-manager module cannot
        # see the NixOS hostname, and this directory is already where machine differences are expressed.
        home.activation.restoreLaptopHyprland = ''
          laptopLua=/home/hydenix/hydenix-dotfiles/modules/hm/config/hypr/laptop.lua
          hyprDir=${config.home-manager.users.hydenix.home.homeDirectory}/.config/hypr
          if [ -e "$laptopLua" ]; then
            mkdir -p "$hyprDir"
            ln -f "$laptopLua" "$hyprDir/laptop.lua"
          fi
        '';
      };
    };
  };
}
