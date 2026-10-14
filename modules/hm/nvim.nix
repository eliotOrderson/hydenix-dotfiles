# The nvim configuration lives in the working clone and is linked into place by
# modules/hm/path.nix, which symlinks the directory so LazyVim can rewrite
# lazy-lock.json in the checkout.
{ pkgs, ... }:
{
  hydenix.hm.editors = {
    enable = true;
    vscode = {
      enable = true;
      wallbash = true;
    };

    vim = false;
    neovim = false;
    default = "nvim";
  };

  programs.neovim = {
    enable = true;
    viAlias = true;
    vimAlias = true;

    # Without this, home-manager generates its own ~/.config/nvim/init.lua and refuses to take over
    # the one that is already there, because the file behind the ~/.config/nvim symlink is the
    # checkout's own init.lua and the two differ. checkLinkTargets aborts the whole activation on
    # that, so nothing else gets linked either: no ~/.config/hypr/hyprland.lua, no
    # ~/.local/share/hypr/hyde.lua, and Hyprland then falls back to the old hyprlang config and
    # reports a screenful of errors about options that no longer exist.
    #
    # The option exists for exactly this arrangement ("manage your own init.lua imperatively").
    sideloadInitLua = true;

    # Both providers used to default to true and now default to false. home.stateVersion is below
    # 26.05, so home-manager keeps the old default and warns on every evaluation. Nothing here uses
    # them: nvim-dap-python and neotest-python drive an external interpreter, they do not embed
    # Python in nvim, and nothing references the :python3 or :ruby providers. Stating the new
    # default explicitly is what the warning asks for and keeps the closure smaller.
    withPython3 = false;
    withRuby = false;

    extraPackages = with pkgs; [
      git
      gcc
      gnumake

      # nix Related
      statix
      nixfmt
    ];

  };
}
