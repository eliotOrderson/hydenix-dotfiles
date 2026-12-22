{ pkgs, ... }:

{
  imports = [
    ./kitty.nix
    ./nvim.nix
    ./input-method.nix
    ./services.nix
    ./theme.nix
    ./zsh.nix
    ./xdg.nix
    ./path.nix # manage config file hard link
    ./git.nix
    ./opt_packages.nix
  ];

  # home-manager options go here
  home.packages =
    let
      releaseBins = import ./release-bins.nix { inherit pkgs; };
    in
    [
      pkgs.google-chrome
      pkgs.yazi
      pkgs.zoxide
      pkgs.direnv
      pkgs.nix-init
      pkgs.nix-search-cli
      pkgs.obsidian
      pkgs.gh # github cli
      pkgs.git-lfs
      pkgs.tokei
      pkgs.inotify-tools
      pkgs.ast-grep
      pkgs.elan

      # base cli
      pkgs.unzip
      pkgs.wget
      pkgs.ripgrep
      pkgs.fd
      pkgs.tree
      pkgs.mdcat
      # Renamed upstream; defuddle-cli still resolves but warns on every evaluation.
      pkgs.defuddle
      # Official Node LTS binary: nixpkgs' build breaks DSH's native addon.
      releaseBins.nodejs

      # improves some bash-output compression paths
      pkgs.shellcheck
      pkgs.yq
      pkgs.scc

      # prebuilt releases
      releaseBins.uv

      # unstable
      pkgs.unstable.zed-editor-fhs
      pkgs.unstable.pnpm

      # rust dev tools
      pkgs.rustup
      pkgs.clang
      pkgs.mold
      pkgs.sccache
    ];

  # Visit https://github.com/eliotOrderson/hydenix/blob/main/docs/options.md for more options
  hydenix = {
    hm = {

      # hydenix home-manager options go here
      enable = true;
      dolphin.enable = true;
      lockscreen = {
        enable = false; # enable lockscreen module
        hyprlock = false; # enable hyprlock lockscreen
        swaylock = false; # enable swaylock lockscreen
      };
      python.extraPackages =
        ps: with ps; [
          numpy
          pandas
          pillow
        ];
    };
  };

}
