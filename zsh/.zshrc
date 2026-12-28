# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:/usr/local/bin:$PATH
# [[ $TERM == "dumb" ]] && unsetopt zle && PS1='$ ' && return

# Path to your oh-my-zsh installation.
export ZSH="$HOME/.oh-my-zsh"
export PATH=$PATH:$HOME/dev/tools/bin
export PATH=$PATH:$HOME/.local/bin:$HOME/.docker/bin:$HOME/.cargo/bin:$REX_BIN_DIR
export PAGER=moor

# Set name of the theme to load --- if set to "random", it will
# load a random theme each time oh-my-zsh is loaded, in which case,
# to know which specific one was loaded, run: echo $RANDOM_THEME
# See https://github.com/ohmyzsh/ohmyzsh/wiki/Themes
ZSH_THEME=""

# Set list of themes to pick from when loading at random
# Setting this variable when ZSH_THEME=random will cause zsh to load
# a theme from this variable instead of looking in $ZSH/themes/
# If set to an empty array, this variable will have no effect.
# ZSH_THEME_RANDOM_CANDIDATES=( "robbyrussell" "agnoster" )

# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to use hyphen-insensitive completion.
# Case-sensitive completion must be off. _ and - will be interchangeable.
# HYPHEN_INSENSITIVE="true"

# Uncomment one of the following lines to change the auto-update behavior
# zstyle ':omz:update' mode disabled  # disable automatic updates
# zstyle ':omz:update' mode auto      # update automatically without asking
# zstyle ':omz:update' mode reminder  # just remind me to update when it's time

# Uncomment the following line to change how often to auto-update (in days).
# zstyle ':omz:update' frequency 13

# Uncomment the following line if pasting URLs and other text is messed up.
# DISABLE_MAGIC_FUNCTIONS="true"

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
# DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# You can also set it to another string to have that shown instead of the default red dots.
# e.g. COMPLETION_WAITING_DOTS="%F{yellow}waiting...%f"
# Caution: this setting can cause issues with multiline prompts in zsh < 5.7.1 (see #5765)
COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# You can set one of the optional three formats:
# "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# or set a custom format using the strftime function format specifications,
# see 'man strftime' for details.
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder


# to get pure prompt working
fpath+=/opt/homebrew/share/zsh/site-functions

# Which plugins would you like to load?
# Standard plugins can be found in $ZSH/plugins/
# Custom plugins may be added to $ZSH_CUSTOM/plugins/
# Example format: plugins=(rails git textmate ruby lighthouse)
# Add wisely, as too many plugins slow down shell startup.
plugins=(git docker git-extras history tmux fasd zsh-syntax-highlighting zsh-autosuggestions)

export EDITOR=vim
source $ZSH/oh-my-zsh.sh

# Keep vi editing mode; Starship renders the matching insert/normal prompt.
bindkey -v
export KEYTIMEOUT=1
bindkey '^P' up-history
bindkey '^N' down-history
bindkey '^?' backward-delete-char
bindkey '^h' backward-delete-char
bindkey '^w' backward-kill-word
bindkey '^r' history-incremental-search-backward


# Checks if a passed file exists and sources it
#
# Args: $1: file to source if it exists
function __source_if_found()
{
    [ -f "${1}" ] && source "${1}"
}

files=(
    ~/dot/usq/alias/al.sh
    ~/dot/usq/functions/fn.sh
    ~/.fzf.zsh
    /usr/share/doc/fzf/examples/key-bindings.zsh
    /usr/share/doc/fzf/examples/completion.zsh
)

for f in ${files[@]}; do
    __source_if_found "${f}"
done

psg() {
    ps aux | grep "$@"
}

bindkey "^A" vi-beginning-of-line
bindkey "^E" vi-end-of-line

ec() {
    emacsclient -n --tty "$@"
}

et() {
    emacsclient -nw "$@"
}

alias emacs="/Applications/Emacs.app/Contents/MacOS/Emacs -nw"
alias bz=bazel
alias gs=git status
# User configuration

# export MANPATH="/usr/local/man:$MANPATH"

# You may need to manually set your language environment
export LANG=en_US.UTF-8 LC_CTYPE=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Compilation flags
# export ARCHFLAGS="-arch x86_64"

# Set personal aliases, overriding those provided by oh-my-zsh libs,
# plugins, and themes. Aliases can be placed here, though oh-my-zsh
# users are encouraged to define aliases within the ZSH_CUSTOM folder.
# For a full list of active aliases, run `alias`.
#
# Example aliases
# alias zshconfig="mate ~/.zshrc"
# alias ohmyzsh="mate ~/.oh-my-zsh"

# openjdk
export PATH="/opt/homebrew/opt/openjdk/bin:$PATH"

function clean_emacs_dir() {
    find ~/.emacs.d/ -name "*.elc" -delete
    find ~/.emacs.d/ -name "*.eln" -delete
}

eval "$(zoxide init zsh)"

function y() {
	local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
	yazi "$@" --cwd-file="$tmp"
	if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
		builtin cd -- "$cwd"
	fi
	rm -f -- "$tmp"
}


tempe () {
    cd "$(mktemp -d)"
    chmod -R 0700 .
    if [[ $# -eq 1 ]]; then
        \mkdir -p "$1"
        cd "$1"
        chmod -R 0700 .
    fi
}

linbox() {
    export IP=$(ifconfig en0 | grep inet | awk '$1=="inet" {print $2}')

    # Allow connections from Docker
    xhost + $IP

    docker run -it --rm \
           -e Foo=12 \
           -e DISPLAY=$IP:0 \
           -v $(pwd):/home/dev/workspace \
           linbox
}

linbox_rebuild() {
    docker build -t linbox /Users/michaelconrads/dev/linbox/
}

linbox_edit() {
    vim /Users/michaelconrads/dev/linbox/Dockerfile
}

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - zsh)"

alias -s json='jless'
alias -s md=bat
alias -s toml=bat

alias -g NE='2>/dev/null'
alias -g NO='>/dev/null'
alias -g NUL='>/dev/null 2>&1'
alias vim=nvim
alias ls='eza'
alias lt='ls -T -L1'
alias ltt='ls -T -L2'
alias lttt='ls -T -L3'



# Open the current command in your $EDITOR (e.g., neovim)
# # Press Ctrl+X followed by Ctrl+E to trigger
autoload -Uz edit-command-line
zle -N edit-command-line
#
# # For Vi mode users:
bindkey -M vicmd 'q' edit-command-line

export PATH="$HOME/.local/bin:/Users/michaelconrads/.emacs.d/bin:$PATH"
export EDITOR=nvim
export VISUAL=nvim

eval "$(starship init zsh)"

# Keep the block/beam cursor feedback from the old Pure setup.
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
