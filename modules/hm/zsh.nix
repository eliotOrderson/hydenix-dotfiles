{ pkgs, ... }:
{

  programs.zsh = {

    plugins = [
      {
        name = "zsh-nix-shell";
        file = "nix-shell.plugin.zsh";
        src = pkgs.fetchFromGitHub {
          owner = "chisui";
          repo = "zsh-nix-shell";
          rev = "v0.8.0";
          sha256 = "1lzrn0n4fxfcgg65v0qhnj7wnybybqzs4adz7xsrkgmcsr0ii8b7";
        };
      }
    ];

    history = {
      size = 50000;
      save = 50000;
      path = "$HOME/hydenix-dotfiles/modules/hm/config/zsh/zsh_history";
      share = true; # Equivalent to SHARE_HISTORY
      extended = true; # Equivalent to EXTENDED_HISTORY
      ignoreDups = true; # Equivalent to HIST_IGNORE_DUPS
      ignoreAllDups = true; # Equivalent to HIST_IGNORE_ALL_DUPS
      ignoreSpace = true; # Equivalent to HIST_IGNORE_SPACE
    };

  };

  hydenix.hm.shell.zsh = {
    plugins = [
      "sudo"
    ];

    configText = ''
       setopt CORRECT

       # 0x1c (ctrl+\) must reach programs that want it (nvim runs in raw mode,
       # so it sees the byte either way); in cooked mode the tty layer would
       # turn it into SIGQUIT and kill the foreground command
       stty quit undef

       eval "$(direnv hook zsh)"
      eval "$(zoxide init zsh)"
      export PATH=$PATH:~/.npm-global/bin:~/.bun/bin:~/.cache/.bun/bin
      [ -r /run/secrets/tvly_key ] && export TAVILY_API_KEY="$(cat /run/secrets/tvly_key)"

       function lf() {
           local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
           yazi "$@" --cwd-file="$tmp"
           if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
           builtin cd -- "$cwd"
           fi
           rm -f -- "$tmp"
       }

       unlock-git() {
           echo "⚠️ Remote operation detected. Mem Key is being automatically unlocked..."
           export SOPS_AGE_KEY=$(sudo nix run nixpkgs#ssh-to-age -- -private-key -i /etc/ssh/ssh_host_ed25519_key)
           [ -z "$SSH_AUTH_SOCK" ] && eval $(ssh-agent -s) > /dev/null
           nix run nixpkgs#sops -- -d --extract '["github_private_key"]' ~/hydenix/modules/system/config/secrets.yaml | ssh-add - 2>/dev/null
           unset SOPS_AGE_KEY
      }

       cgit() {
           if [[ " push pull fetch clone " =~ " $1 " ]]; then
           ssh-add -l >/dev/null 2>&1 || unlock-git || return 1
           fi
           command git "$@"
       }

       # list top10 memory usage
       alias top10="ps auxww --sort=-rss | head -n 11 | awk 'NR==1{printf \"%-8s %-10s %-10s %-15s %s\n\", \"USER\", \"PID\", \"%CPU\", \"MEM_USED\", \"COMMAND\"} NR>1{printf \"%-8s %-10s %-10s %-15.2f MB  %s\n\", \$1, \$2, \$3, \$6/1024, \$11}'"
       alias tar-zstd="tar -I 'zstd -T0' -cvf"
       alias untar-zstd="tar -I 'zstd -T0' -vxf"
       alias ssh="kitty +kitten ssh"
       alias rm="trash"
    '';

  };
}
