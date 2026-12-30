{ config, lib, pkgs, ... }:
{
  home.stateVersion = "26.11";

  home.packages = with pkgs; [
    bat
    btop
    direnv
    dysk
    dust
    emacs31
    eza
    fd
    ghostty-bin
    gh
    jq
    kind
    ncdu
    openssh
    process-compose
    ripgrep
    rsync
    tmux
    tree
    plantuml
  ];

  # Home Manager adds this path to the user's shell PATH.
  home.sessionPath = [
    "$HOME/.local/bin"
    "$HOME/dev/tools/bin"
    "$HOME/.docker/bin"
    "$HOME/.cargo/bin"
    "$HOME/.emacs.d/bin"
    "/opt/homebrew/bin"
    "/opt/homebrew/opt/openjdk/bin"
  ];

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    PAGER = "moor";
    LANG = "en_US.UTF-8";
    LC_CTYPE = "en_US.UTF-8";
  };

  programs.neovim = {
    enable = true;
    defaultEditor = true;
    initLua = ''
      vim.cmd("source " .. vim.fn.fnameescape(vim.fn.expand("~/dto/vim/.vimrc")))
    '';
  };

  programs.git = {
    enable = true;
    settings = {
      include.path = "~/dot/delta-themes.gitconfig";

      core.pager = "delta";
      interactive.diffFilter = "delta --color-only";

      delta = {
        navigate = true;
        dark = true;
        line-numbers = true;
        side-by-side = true;
      };

      alias = {
        st = "status --short --branch";
        co = "checkout";
        sw = "switch";
        br = "branch";
        cm = "commit";
        amend = "commit --amend --no-edit";
        lg = "log --graph --pretty=format:'%Cred%h%Creset -%C(yellow)%d%Creset %s %Cgreen(%cr) %C(bold blue)<%an>%Creset' --abbrev-commit --date=relative --decorate --all";
        lf = "log --oneline --decorate --graph --abbrev-commit --compact-summary";
      };

      user = {
        name = "Michael Conrads";
        email = "michaelconrads@me.com";
      };

      commit.verbose = true;
      diff.algorithm = "histogram";
      merge.conflictstyle = "zdiff3";
      pull.rebase = true;
      rebase.autostash = true;
      push.autosetupremote = true;
    };
  };

  programs.rex.enable = true;
  programs.rex.sshGuard = false;

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.starship = {
    enable = true;
    enableZshIntegration = true;

    settings = {
      format = "$directory$git_branch$git_status\n$character";
      right_format = "$cmd_duration";

      directory = {
        style = "blue";
        truncation_length = 0;
        truncate_to_repo = false;
        before_repo_root_style = "blue";
        repo_root_style = "red";
      };

      git_branch = {
        format = "on [$branch]($style) ";
        style = "bright-black";
      };

      git_status.format = "([$all_status$ahead_behind]($style)) ";

      cmd_duration = {
        min_time = 2000;
        format = "took [$duration]($style)";
        style = "yellow";
      };

      character = {
        success_symbol = "[\\[I\\] ❯](bold magenta)";
        error_symbol = "[\\[I\\] ❯](bold red)";
        vimcmd_symbol = "[\\[N\\] ❮](bold green)";
      };
    };
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autocd = true;
    defaultKeymap = "viins";

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    history = {
      size = 10000;
      save = 10000;
      share = true;
    };

    oh-my-zsh = {
      enable = true;
      theme = "";
      plugins = [ "git" "docker" "git-extras" "history" "tmux" "fasd" ];
    };

    shellAliases = {
      emacs = "/Applications/Emacs.app/Contents/MacOS/Emacs -nw";
      bz = "bazel";
      gs = "git status";
      vim = "nvim";
      ls = "eza";
      lt = "eza -T -L1";
      ltt = "eza -T -L2";
      lttt = "eza -T -L3";
      ltttt = "eza -T -L4";
    };

    initContent = lib.mkMerge [
      (lib.mkOrder 550 ''
        COMPLETION_WAITING_DOTS="true"
      '')
      (lib.mkOrder 1050 ''
        # Oh My Zsh loads after Home Manager's default keymap setup, so select
        # vi mode again here, as the former Pure setup did after OMZ startup.
        bindkey -v
        KEYTIMEOUT=1
        bindkey -M viins '^[' vi-cmd-mode
        [[ -n "$REX_BIN_DIR" ]] && path+=("$REX_BIN_DIR")

        function __source_if_found() {
          [[ -f "$1" ]] && source "$1"
        }

        for f in ~/dot/usq/alias/al.sh ~/dot/usq/functions/fn.sh; do
          __source_if_found "$f"
        done
        export EDITOR=nvim VISUAL=nvim

        psg() {
          ps aux | grep "$@"
        }

        bindkey '^A' vi-beginning-of-line
        bindkey '^E' vi-end-of-line
        bindkey '^P' up-history
        bindkey '^N' down-history
        bindkey '^?' backward-delete-char
        bindkey '^h' backward-delete-char
        bindkey '^w' backward-kill-word
        bindkey '^r' history-incremental-search-backward

        ec() {
          emacsclient -n --tty "$@"
        }

        et() {
          emacsclient -nw "$@"
        }

        clean_emacs_dir() {
          find ~/.emacs.d/ -name "*.elc" -delete
          find ~/.emacs.d/ -name "*.eln" -delete
        }

        function y() {
          local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
          yazi "$@" --cwd-file="$tmp"
          if cwd="$(command cat -- "$tmp")" && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
            builtin cd -- "$cwd"
          fi
          rm -f -- "$tmp"
        }

        tempe() {
          cd "$(mktemp -d)"
          chmod -R 0700 .
          if [[ $# -eq 1 ]]; then
            mkdir -p "$1"
            cd "$1"
            chmod -R 0700 .
          fi
        }

        linbox() {
          export IP=$(ifconfig en0 | awk '$1 == "inet" {print $2}')
          xhost + "$IP"
          docker run -it --rm -e Foo=12 -e DISPLAY="$IP:0" -v "$(pwd):/home/dev/workspace" linbox
        }

        linbox_rebuild() {
          docker build -t linbox /Users/michaelconrads/dev/linbox/
        }

        linbox_edit() {
          nvim /Users/michaelconrads/dev/linbox/Dockerfile
        }

        alias -s json='jless'
        alias -s md='bat'
        alias -s toml='bat'
        alias -g NE='2>/dev/null'
        alias -g NO='>/dev/null'
        alias -g NUL='>/dev/null 2>&1'

        autoload -Uz edit-command-line
        zle -N edit-command-line
        bindkey -M vicmd 'q' edit-command-line

        # Preserve the insert/normal cursor shapes from the former Pure setup.
        autoload -Uz add-zle-hook-widget
        function _set_vi_cursor_shape() {
          if [[ $KEYMAP == vicmd ]]; then
            printf '\e[1 q'
          else
            printf '\e[5 q'
          fi
        }
        add-zle-hook-widget zle-keymap-select _set_vi_cursor_shape
        add-zle-hook-widget zle-line-init _set_vi_cursor_shape
      '')
    ];
  };

  programs.home-manager.enable = true;

  home.file = {
    ".spacemacs".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dto/emacs/.spacemacs";
    ".vimrc".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/dto/vim/.vimrc";
  };
}
