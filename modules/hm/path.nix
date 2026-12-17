{ config, ... }:

# Restore repo configs via hard links on every rebuild.
# Hard links survive apps that reject symlinked config dirs.
# Directories an app rewrites itself get a symlink instead: see linkDir.
#
# NOTE: cfg must point at the *mutable working clone*, not a store path.
# A Nix path literal (e.g. `./config`) is copied into /nix/store, and /nix is a
# separate mount on this machine, so `ln` would fail with "Invalid cross-device
# link" — hard links cannot cross filesystems. Keep this path in sync with the
# checkout location and with modules/hm/nvim.nix.
let
  home = config.home.homeDirectory;
  cfg = "/home/hydenix/hydenix-dotfiles/modules/hm/config";

  restoreFile = src: dst: ''
    if [ -e '${src}' ]; then
      mkdir -p "$(dirname '${dst}')"
      ln -f '${src}' '${dst}'
    fi
  '';

  # Link every file under src into dst, skipping log files.
  restoreDir = src: dst: ''
    if [ -d '${src}' ]; then
      while IFS= read -r f; do
        rel="''${f#'${src}'}"
        mkdir -p "${dst}/$(dirname "$rel")"
        ln -f "$f" "${dst}/$rel"
      done < <(find '${src}' -type f ! -name '*.log')
    fi
  '';

  # Symlink dst at src so config writes land in the working clone.
  # Needed for apps that save with write-to-temp + rename (fcitx5's
  # StandardPaths::safeSave does): the rename replaces the inode and silently
  # breaks a hard link, leaving the repo copy stale and invisible to git.
  # Any existing dst is owned by us, so it is discarded like restoreDir does.
  linkDir = src: dst: ''
    if [ -d '${src}' ] && [ ! -L '${dst}' ]; then
      rm -rf '${dst}'
      mkdir -p "$(dirname '${dst}')"
      ln -sfn '${src}' '${dst}'
    fi
  '';

  # Symlink dst at src even when dst is already a symlink, so a link that points somewhere else is
  # moved rather than left alone. linkDir deliberately skips the existing case, which is right for
  # fcitx5: churning a correct link on every switch buys nothing. nvim needs the opposite. An
  # earlier deployment left ~/.config/nvim pointing into its own home-manager generation, and that
  # link has to end up on the checkout, or the configuration keeps resolving through a generation
  # that will eventually be garbage collected.
  retargetDir = src: dst: ''
    if [ -d '${src}' ]; then
      mkdir -p "$(dirname '${dst}')"
      ln -sfn '${src}' '${dst}'
    fi
  '';

  # Symlink a single file at dst. For configs written with atomic save (temp +
  # rename): a hard link is broken by the rename, but vinput's AtomicWriteTextFile
  # resolves symlinks first and renames onto the resolved target, so edits made by
  # the app land back in the repo copy.
  linkFile = src: dst: ''
    if [ -e '${src}' ]; then
      mkdir -p "$(dirname '${dst}')"
      ln -sfn '${src}' '${dst}'
    fi
  '';
in
{
  home.activation.restoreConfigs = config.lib.dag.entryAfter [ "writeBoundary" ] ''
    ${restoreFile "${cfg}/shaders/self_vibrance.frag" "${home}/.config/hypr/shaders/self_vibrance.frag"}
    ${restoreFile "${cfg}/hypr/hyprland.lua" "${home}/.config/hypr/hyprland.lua"}

    # hyprland.lua is the entry point and requires the parts from conf/ beside it. The directory is
    # ours alone, so it can be linked whole; laptop.lua is deliberately not in it, because that file
    # is linked per host and the desktop must not receive it.
    ${restoreDir "${cfg}/hypr/conf" "${home}/.config/hypr/conf"}
    ${restoreFile "${cfg}/npm/npmrc" "${home}/.npmrc"}
    ${restoreDir "${cfg}/zed" "${home}/.config/zed"}
    ${linkDir "${cfg}/fcitx5/fcitx5" "${home}/.config/fcitx5"}
    ${retargetDir "${cfg}/nvim" "${home}/.config/nvim"}
    ${restoreDir "${cfg}/fcitx5/rime" "${home}/.local/share/fcitx5/rime"}
    ${restoreFile "${cfg}/clash/rules.yml" "${home}/.local/share/io.github.clash-verge-rev.clash-verge-rev/profiles/Merge.yaml"}
    ${linkFile "${cfg}/vinput/config.json" "${home}/.config/vinput/config.json"}
  '';
}
