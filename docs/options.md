<img align="right" width="75px" alt="NixOS" src="https://github.com/HyDE-Project/HyDE/blob/master/Source/assets/nixos.png?raw=true"/>

# hydenix options

- [hydenix options](#hydenix-options)
  - [module documentation](#module-documentation)
  - [required options](#required-options)
  - [default options](#default-options)

## module documentation

going to let you in on a secret: the nix options system *is* the documentation.\
let's walk through an example. say you want to find info about `hydenix.hm.theme`.\
the easiest way is to search the github repo for the options:

[search for `hydenix.hm.theme`](https://github.com/eliotOrderson/hydenix/search?q=hydenix.hm.theme)

you'll see the options in the search results, something like this:

![options search example](./assets/option-search.png)

click on the file to see the actual options definition, which looks something like this:

```nix
  options.hydenix.hm.theme = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.hydenix.hm.enable;
      description = "Enable theme module";
    };

    active = lib.mkOption {
      type = lib.types.str;
      default = "Catppuccin Mocha";
      description = "Active theme name";
    };

    themes = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "Catppuccin Mocha"
        "Catppuccin Latte"
      ];
      description = "Available theme names";
    };
  };
```

notice that `active` has type `str`, which means it accepts a string.
so you'd configure it like this:

```nix
hydenix.hm.theme.active = "Catppuccin Mocha";
```

you can find the full list of option types in the [nixos manual](https://nlewo.github.io/nixos-manual-sphinx/development/option-types.xml.html).

## required options

these are the required options for hydenix.
you *must* set these options or else hydenix will not load.

```nix
{
  hydenix = {
    enable = true; # enable hydenix - required, default false
    hostname = "hydenix"; # hostname
    timezone = "America/Vancouver"; # timezone
    locale = "en_CA.UTF-8"; # locale
    hm.enable = true;
  };
}
```

## default options

below are the default options for hydenix. they are in *object format* and any options you may follow the steps above to see any of the options implementation and documentation.

> [!important]
> `hydenix.hm` options must be used within a home-manager module, eg `./modules/hm/default.nix`.

```nix
{
  hydenix = {

    # important options
    enable = true; # enable hydenix - required, default false
    hostname = "hydenix"; # hostname
    timezone = "America/Vancouver"; # timezone
    locale = "en_CA.UTF-8"; # locale

    # nixos hydenix options
    audio.enable = true; # enable audio module
    boot = {
      enable = true; # enable boot module
      useSystemdBoot = true; # disable for GRUB
      grubTheme = "Retroboot"; # or "Pochita"
      grubExtraConfig = ""; # additional GRUB configuration
      kernelPackages = pkgs.linuxPackages_zen; # default zen kernel
    };
    gaming.enable = true; # enable gaming module
    hardware.enable = true; # enable hardware module
    network.enable = true; # enable network module
    nix.enable = true; # enable nix module
    sddm.enable = true; # enable sddm module

    system.enable = true; # enable system module

    # home-manager hydenix options
    hm = {
      enable = true; # enable home-manager module
      comma.enable = true; # useful nix tool to run software without installing it first
      dolphin.enable = true; # file manager
      editors = {
        enable = true; # enable editors module
        neovim = true; # enable neovim module
        vscode = {
          enable = true; # enable vscode module
          wallbash = true; # deprecated: HyDE no longer ships the wallbash extension for vscode
        };
        vim.enable = true; # enable vim module
        default = "code"; # default text editor
      };
      fastfetch.enable = true; # fastfetch configuration
      firefox.enable = true; # enable firefox module
      git = {
        enable = true; # enable git module
        name = null; # git user name eg "John Doe"
        email = null; # git user email eg "john.doe@example.com"
      };
      gtk.enable = true; # enable gtk module
      hyde.enable = true; # enable hyde module

      # HyDE v26.08.21 writes its Hyprland configuration in Lua, and these options went with the
      # hyprlang files they used to write: animations, shaders, workflows, hypridle, keybindings,
      # windowrules, nvidia, pyprland and monitors no longer exist under hydenix.hm.
      #
      # HyDE's entry point is ~/.local/share/hypr/hyde.lua, and it loads ~/.config/hypr/hyprland.lua
      # last. hydenix seeds that second file as a writable copy, so keybinds, window rules and
      # monitors are set there, in Lua. See the FAQ, HyDE's MIGRATION-LUA.md and KEYBINDINGS.md.
      lockscreen = {
        enable = true; # enable lockscreen module
        hyprlock = true; # enable hyprlock lockscreen
        swaylock = false; # enable swaylock lockscreen
      };
      notifications.enable = true; # enable notifications module
      portal.enable = true; # enable the xdg desktop portal backend configuration
      qt.enable = true; # enable qt module
      rofi.enable = true; # enable rofi module
      screenshots = {
        enable = true; # enable screenshots module
        grim.enable = true; # enable grim screenshot tool
        slurp.enable = true; # enable slurp region selection tool
        satty.enable = false; # enable satty screenshot annotation tool
        swappy.enable = true; # enable swappy screenshot editor
      };
      shell = {
        enable = true; # enable shell module
        zsh = {
          enable = true; # enable zsh shell
          plugins = [ "sudo" ]; # zsh plugins
          configText = ""; # zsh config text
        };
        bash.enable = false; # enable bash shell
        fish.enable = false; # enable fish shell
        pokego.enable = false; # enable Pokemon ASCII art scripts
        p10k.enable = false; # enable p10k prompt
        starship.enable = true; # enable starship prompt
      };
      social = {
        enable = true; # enable social module
        discord.enable = true; # enable discord module
        vesktop.enable = true; # enable vesktop module
      };
      spotify.enable = true; # enable spotify module
      terminals = {
        enable = true; # enable terminals module
        kitty = {
          enable = true; # enable kitty terminal
          configText = ""; # kitty config text
        };
      };
      theme = {
        enable = true; # enable theme module
        active = "Catppuccin Mocha"; # active theme name
        themes = [ "Catppuccin Mocha" "Catppuccin Latte" ]; # default enabled themes, full list in https://github.com/eliotOrderson/hydenix/tree/main/hydenix/sources/themes
      };
      uwsm.enable = true; # enable uwsm module
      waybar = {
        enable = true; # enable waybar module
        userStyle = ""; # custom waybar user-style.css
      };
      wlogout.enable = true; # enable wlogout module
      xdg.enable = true; # enable xdg module
    };
  };
}
