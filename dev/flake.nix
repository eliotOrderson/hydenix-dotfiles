# A second entry point that builds these machines against the hydenix checkout that sits next to
# this repository, instead of the published one.
#
# `--override-input hydenix path:/home/hydenix/hydenix` does the same thing, but it has to be
# repeated on every nixos-rebuild, nix build and nix flake check, and it is easy to forget on one of
# them and silently test the published hydenix instead. Naming the override once here keeps
# flake.nix pinned to GitHub — so a fresh clone on another machine still resolves — and leaves the
# commands short:
#
#   sudo nixos-rebuild switch --flake ./dev#desktop
#   nix build ./dev#nixosConfigurations.laptop.config.system.build.toplevel
#
# `parent.inputs.hydenix.follows` is what redirects the main flake's own input; the host modules and
# the lock file are the same ones, so this changes which hydenix is used and nothing else.
#
# The path is absolute and has to be kept in sync with the checkout location, like the one in
# modules/hm/path.nix: a relative `path:` inside a flake resolves against the flake's copy in the
# store, not against this directory, so `../../hydenix` lands on /nix/store/hydenix.
#
# When the local checkout is not there, use the repository itself: --flake .#desktop
{
  inputs = {
    hydenix.url = "path:/home/hydenix/hydenix";

    parent = {
      url = "path:..";
      inputs.hydenix.follows = "hydenix";
    };
  };

  outputs =
    { parent, ... }:
    {
      inherit (parent) nixosConfigurations;
    };
}
