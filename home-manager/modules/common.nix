{ config, pkgs, lib, ... }:

{
  # Username and homeDirectory are now defined in hosts/<host>.nix

  # This value determines the Home Manager release that your configuration is
  # compatible with. This helps avoid breakage when a new Home Manager release
  # introduces backwards incompatible changes.
  #
  # You should not change this value, even if you update Home Manager. If you do
  # want to update the value, then make sure to first check the Home Manager
  # release notes.
  home.stateVersion = "24.11"; # Please read the comment before changing.

  home.activation = {
    rsync-home-manager-applications = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      rsyncArgs="--archive --checksum --chmod=-w --copy-unsafe-links --delete"
      apps_source="$genProfilePath/home-path/Applications"
      mac_apps="$HOME/Applications/Nix Apps"
      $DRY_RUN_CMD mkdir -p "$mac_apps"
      $DRY_RUN_CMD ${pkgs.rsync}/bin/rsync ''${rsyncArgs} "$apps_source/" "$mac_apps/"
    '';
  };

  home.packages = with pkgs; [
    age
    bat
    btop
    delve
    fd
    fzf
    gh
    ghostscript
    go
    gofumpt
    gopls
    gotestsum
    httpie
    htop
    imagemagick
    k9s
    kind
    kubecolor
    kubectl
    kubectl-klock
    kubectx
    kubernetes-helm
    lazygit
    lsd
    lua-language-server
    mermaid-cli
    neovim
    nodejs
    opentofu
    python3
    ripgrep
    shellcheck
    sops
    stern
    stylua
    talosctl
    tealdeer
    terraform-ls
    tilt
    tmux
    tree-sitter
    virtualenv
    yaml-language-server
    yq-go
    (pkgs.bun.overrideAttrs (oldAttrs: rec {
      version = "1.4.4";
      src = pkgs.fetchurl {
        url = "https://github.com/oven-sh/bun/releases/download/bun-v${version}/bun-${if pkgs.stdenv.hostPlatform.isDarwin then "darwin" else "linux"}-${if pkgs.stdenv.hostPlatform.isAarch64 then "aarch64" else "x64"}.zip";
        sha256 = {
          "aarch64-darwin" = "sha256-wkDX8My5DCY6hJ/NsJt+5iYw2SE0jtaq/ahrnVd7xRA=";
          "x86_64-linux" = "sha256-v4zL+ysLgBWeD5ptFcVTF63YB3U028YTCj7bUvzLOVw=";
        }.${pkgs.stdenv.hostPlatform.system} or pkgs.lib.fakeSha256;
      };
    }))
    # # It is sometimes useful to fine-tune packages, for example, by applying
    # # overrides. You can do that directly here, just don't forget the
    # # parentheses. Maybe you want to install Nerd Fonts with a limited number of
    # # fonts?
    # (pkgs.nerdfonts.override { fonts = [ "FantasqueSansMono" ]; })

    # # You can also create simple shell scripts directly inside your
    # # configuration. For example, this adds a command 'my-hello' to your
    # # environment:
    # (pkgs.writeShellScriptBin "my-hello" ''
    #   echo "Hello, ${config.home.username}!"
    # '')
  ];

  home.file = {
    ".vimrc".source = lib.mkDefault ../../.vimrc;
    ".tmux.conf".source = lib.mkDefault ../../.tmux.conf;
    ".config/starship.toml".source = lib.mkDefault ../../starship.toml;
    ".config/alacritty/alacritty.toml".source = lib.mkDefault ../../alacritty.toml;
    ".config/ghostty".source = lib.mkDefault ../../ghostty;
    ".config/aerospace/aerospace.toml".source = lib.mkDefault ../../aerospace.toml;
    ".config/zsh.md".source = lib.mkDefault ../../docs/zsh.md;
  };

  programs.git = {
    enable = true;
    settings = {
      # Keep identity in each machine's ~/.gitconfig.
      user.useConfigOnly = true;
      core.editor = "nvim";
      core.excludesFile = "~/.gitignore";
      init.defaultBranch = "main";
      fetch.prune = true;
      push.autoSetupRemote = true;
      merge.conflictStyle = "zdiff3";
      rerere.enabled = true;
      diff.algorithm = "histogram";
      branch.sort = "-committerdate";

      alias = {
        pa = "pull --all --prune";
        cm = "commit";
        rc = "rebase --continue";
        can = "commit --amend --no-edit";
        ca = "commit --amend";
        st = "status";
      };
    };
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;

    defaultOptions = [ "--color=dark" ];
    fileWidget.command = "fd --type f --strip-cwd-prefix --hidden --follow --exclude .git --exclude node_modules --exclude target --exclude .direnv";
    fileWidget.options = [ "--preview 'bat -n --color=always {}'" "--bind 'ctrl-/:change-preview-window(down|hidden|)'" ];
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;

    sessionVariables = {
      EDITOR = "nvim";
      PATH = "$HOME/bin:$HOME/.local/bin:$HOME/go/bin:$HOME/.cargo/bin:$PATH:$HOME/.bun/bin/";
      STARSHIP_CONFIG = "${config.home.homeDirectory}/.config/starship.toml";
      SOPS_AGE_KEY_FILE = "$HOME/.config/sops/age/keys.txt";
    };

    shellAliases = {
      ls = "lsd";
      l = "lsd -l";
      la = "lsd -A";
      ll = "lsd -Alg";
      lt = "lsd --tree";
      lg = "lazygit";
      k = "kubecolor";
      vim = "nvim";
      tm = "tmux new -s m || tmux a -t m";
    };

    history = {
      expireDuplicatesFirst = true;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      saveNoDups = true;
      size = 10000;
      path = "${config.home.homeDirectory}/.zsh_history";
    };

    plugins = [
      {
        name = "zsh-completions";
        src = pkgs.fetchFromGitHub {
          owner = "zsh-users";
          repo = "zsh-completions";
          rev = "334c14d1b49ec8393292b16b2a972f20570361ac";
          sha256 = "nrWI/EWHKPIKwFRZnm6nRK7c+9U3NHllW8B3zzAtfNs=";
        };
      }
      {
        name = "zsh-syntax-highlighting";
        src = pkgs.fetchFromGitHub {
          owner = "zsh-users";
          repo = "zsh-syntax-highlighting";
          rev = "c4d95591843d49838b7ad30081e7aba3135a6703";
          sha256 = "4XXqgMaB+l8ZKRJEuxuC1yqQRFhP/0ySELsSJTvjf8k=";
        };
      }
      {
        name = "zsh-history-substring-search";
        src = pkgs.fetchFromGitHub {
          owner = "zsh-users";
          repo = "zsh-history-substring-search";
          rev = "14c8d2e0ffaee98f2df9850b19944f32546fdea5";
          sha256 = "KHujL1/TM5R3m4uQh2nGVC98D6MOyCgQpyFf+8gjKR0=";
        };
      }
    ];

    initContent = ''
      # Sensible setopts
      setopt AUTO_CD
      setopt AUTO_PUSHD
      setopt PUSHD_IGNORE_DUPS
      setopt PUSHD_SILENT
      setopt PUSHD_MINUS
      setopt HIST_VERIFY
      setopt EXTENDED_GLOB
      setopt INTERACTIVE_COMMENTS

      # Colorization
      export CLICOLOR=1
      export LSCOLORS="exfxcxdxbxegedabagacad"
      zstyle ':completion:*' list-colors ""

      # Basic completion styling
      zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
      zstyle ':completion:*' menu select

      if [ -e '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh' ]; then
        . '/nix/var/nix/profiles/default/etc/profile.d/nix-daemon.sh'
      fi

      source <(kubectl completion zsh)
      compdef _kubectl k kubecolor
      source <(gh completion -s zsh)
      source <(docker completion zsh)

      # History substring search bindings
      zmodload zsh/terminfo
      [[ -n "$terminfo[kcuu1]" ]] && bindkey "$terminfo[kcuu1]" history-substring-search-up
      [[ -n "$terminfo[kcud1]" ]] && bindkey "$terminfo[kcud1]" history-substring-search-down
      bindkey '^[[A' history-substring-search-up
      bindkey '^[[B' history-substring-search-down

      # Zsh line editor
      autoload -Uz edit-command-line
      zle -N edit-command-line
      bindkey -M main '^G' edit-command-line
      bindkey -M main '^[.' insert-last-word

      gws() {
        local entry tree choice
        # Branch names can't contain tabs; worktree paths can even contain newlines.
        IFS= read -r -d $'\0' choice < <(
          git worktree list --porcelain -z |
            while IFS= read -r -d $'\0' entry; do
              case $entry in
                'worktree '*) tree=''${entry#worktree } ;;
                'branch '*|detached)
                  [[ -d $tree ]] && print -rN -- "''${entry#branch refs/heads/}"$'\t'"$tree"
                  ;;
              esac
            done | fzf --read0 --print0 --no-multi --prompt='Worktree> '
        ) || return 1
        cd -- "''${choice#*$'\t'}"
      }

      gnew() {
        if (( $# < 1 || $# > 2 )); then
          print -u2 'usage: gnew <branch> [start-point]'
          return 2
        fi

        # The main checkout is always listed first, even from a linked worktree.
        local main dir
        IFS= read -r -d $'\0' main < <(git worktree list --porcelain -z) || return 1
        main=''${main#worktree }
        dir="$HOME/w/''${main:t}-''${1//\//-}"
        git worktree add --no-track -b "$1" -- "$dir" "''${2-HEAD}" && cd -- "$dir"
      }

      gc() {
        emulate -L zsh
        setopt pipefail
        local branch tree state failed=0
        if (( $# )) && [[ $# != 1 || $1 != --apply ]]; then
          print -u2 'usage: gc [--apply]'
          return 2
        fi

        LC_ALL=C git for-each-ref --format='%(refname:lstrip=2)%00%(worktreepath)%00%(HEAD)%(upstream:track)' refs/heads |
          while IFS= read -r -d $'\0' branch && IFS= read -r -d $'\0' tree && IFS= read -r state; do
            # HEAD is a space for other branches and '*' for the current branch.
            [[ $state == ' [gone]' ]] || continue
            if (( $# == 0 )); then
              [[ -z $tree ]] || print -r -- "Would remove worktree: $tree"
              print -r -- "Would force-delete branch: $branch"
            elif [[ -z $tree ]] || git worktree remove -- "$tree"; then
              git branch -D -- "$branch" || failed=1
            else
              failed=1
            fi
          done || return 1
        return $failed
      }

      zsh-cheatsheet() {
        zle -I
        command bat --paging=always --style=plain "$HOME/.config/zsh.md"
        zle -R
      }
      zle -N zsh-cheatsheet
      # Ctrl+Shift+/ sends ^_; this replaces the default undo binding.
      bindkey -M main '^_' zsh-cheatsheet

      bindkey -r '^[h'
      bindkey -r '^[j'
      bindkey -r '^[k'
      bindkey -r '^[l'
      bindkey -r '^[u'
      bindkey -r '^[i'
      bindkey -r '^[o'
      bindkey -r '^[p'
    '';
  };

  programs.zsh.profileExtra = ''
    # Load private config that we don't want to check in
    if [ -f ~/.zprofile.local ]; then
      source ~/.zprofile.local
    fi
  '';

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
