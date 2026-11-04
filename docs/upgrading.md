<img align="right" width="75px" alt="NixOS" src="https://github.com/HyDE-Project/HyDE/blob/master/Source/assets/nixos.png?raw=true"/>

# upgrading

hydenix can be upgraded, downgraded, or version locked easy.
in your template flake folder, update hydenix to main using:

```bash
nix flake update hydenix
```

or define a specific version in your `flake.nix` template:

```nix
inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    hydenix = {
      # Available inputs:
      # Main: github:eliotOrderson/hydenix
      # Dev: github:eliotOrderson/hydenix/dev
      # Commit: github:eliotOrderson/hydenix/<commit-hash>
      # Version: github:eliotOrderson/hydenix/v1.0.0
      url = "github:eliotOrderson/hydenix";
    };
  };
```

run `nix flake update hydenix` again to load the update, then rebuild your system to apply the changes.

## breaking changes

### HyDE v26.08.21: the hyprland configuration is Lua

HyDE moved its Hyprland configuration from hyprlang to Lua and stopped reading the old `.conf`
files, so anything that wrote them stopped working.

- `hydenix.hm.hyprland.*` is gone -- animations, shaders, workflows, hypridle, keybindings,
  windowrules, nvidia, pyprland and monitors. Those settings live in `~/.config/hypr/hyprland.lua`
  now: [where do I configure hyprland now?](./faq.md#where-do-i-configure-hyprland-now)
- HyDE's entry point is `~/.local/share/hypr/hyde.lua`, which loads `~/.config/hypr/hyprland.lua`
  last, and hydenix seeds that file as a writable copy.
- settings kept in `~/.config/hypr/userprefs.conf` or the other old `.conf` files are not migrated.
  HyDE's [MIGRATION-LUA.md](https://github.com/HyDE-Project/HyDE/blob/master/MIGRATION-LUA.md) maps
  the old files to their Lua replacements.
- the `nixpkgs-hyde` input is gone: one nixpkgs provides the whole stack, and the `hyde` revision in
  the lock decides which HyDE you get.
- `mutable.nix` and its `mutable` option are gone. The trees HyDE only reads are symlinked, and
  everything else is seeded as a writable file:
  [how does hydenix deploy Hyde's configuration?](./faq.md#how-does-hydenix-deploy-hydes-configuration)
- Hyprland has to be 0.55 or newer to read the Lua configuration; the nixpkgs hydenix pins provides
  it.

## when to upgrade

```mermaid
graph TD
    A[v2.3.1] --> B[major]
    A --> C[minor]
    A --> D[patch]
    B --> E[breaking changes<br>review release notes for api changes]
    C --> F[new features<br>safe to update]
    D --> G[bug fixes<br>safe to update]

    style A fill:#c79bf0,stroke:#ebbcba,stroke-width:2px,color:#000
    style B fill:#ebbcba,stroke:#c79bf0,stroke-width:2px,color:#000
    style C fill:#ebbcba,stroke:#c79bf0,stroke-width:2px,color:#000
    style D fill:#ebbcba,stroke:#c79bf0,stroke-width:2px,color:#000
    style E fill:#f6f6f6,stroke:#c79bf0,stroke-width:2px,color:#000
    style F fill:#f6f6f6,stroke:#c79bf0,stroke-width:2px,color:#000
    style G fill:#f6f6f6,stroke:#c79bf0,stroke-width:2px,color:#000
```

<br>

> [!Important]
>
> - **always review [release notes](https://github.com/eliotOrderson/hydenix/releases) for major updates (API changes)**
> - update to minor versions for new features
> - keep up with patches for stability
