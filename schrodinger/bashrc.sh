Here is your updated `.bashrc` file.

I have kept the default bash configuration at the top exactly as you provided. I appended your recovered functionalities to the bottom, filtering out temporary session variables (like `SSH_CLIENT`, `TMUX_PANE`, and `XDG_RUNTIME_DIR`) that change every time you log in.

I also translated your ZSH-specific commands (like `fzf --zsh`) into their Bash equivalents and adapted macOS paths (like `/Users/dwivedi`) to safely use `$HOME` so it works seamlessly on your Linux machine.

```bash
# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
#shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
#[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    #alias grep='grep --color=auto'
    #alias fgrep='fgrep --color=auto'
    #alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
#alias ll='ls -l'
#alias la='ls -A'
#alias l='ls -CF'

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

## Source other files
[ -f ~/.bash_aliases ] && . ~/.bash_aliases
[ -f ~/.bash_functions ] && . ~/.bash_functions
[ -f ~/.bash_prompt ] && . ~/.bash_prompt


# ==============================================================================
# USER CUSTOM CONFIGURATION (RECOVERED)
# ==============================================================================

# --- Path & Homebrew Configuration ---
export HOMEBREW_PREFIX="/home/linuxbrew"
export HOMEBREW_CELLAR="/home/linuxbrew/Cellar"
export HOMEBREW_REPOSITORY="/home/linuxbrew/.linuxbrew"
export INFOPATH="/home/linuxbrew/share/info:$INFOPATH"
export MANPATH="/home/linuxbrew/share/man:$MANPATH"
export PATH="/home/linuxbrew/.linuxbrew/bin:/home/linuxbrew/bin:/home/linuxbrew/sbin:$PATH"
export PATH="$HOME/.local/bin:$HOME/bin:$PATH"

# --- Schrodinger Base Variables ---
export _SCHRODINGER_HOME="/scr/dwivedi/builds"
export SCHRODINGER="$_SCHRODINGER_HOME/latest/build"
export SCHRODINGER_SRC="$_SCHRODINGER_HOME/latest/source"
export SCHRODINGER_CCACHE_MAX_SIZE="8GB"
export TORCHSANI="${SCHRODINGER_SRC}/torchSANI"
export SCHRODINGER_TORCHSANI_VALIDATIONS="$HOME/torchSANI_validations"

# --- Schrodinger Functions ---
function _select_build() {
    if [[ -z "$1" ]]; then
        echo "Error: Build is not specified. Usage: _select_build <branch_name>"
        return 1
    fi

    local branch=$1
    export SCHRODINGER_SRC="$_SCHRODINGER_HOME/$branch/source"
    export SCHRODINGER="$_SCHRODINGER_HOME/$branch/build"
    export TORCHSANI="$SCHRODINGER_SRC/torchSANI"

    echo "SCHRODINGER_SRC is set to $SCHRODINGER_SRC"
    echo "SCHRODINGER is set to $SCHRODINGER"
    echo "TORCHSANI is set to $TORCHSANI"
}

function _create_release_aliases() {
    if [[ -z "$_SCHRODINGER_HOME" ]] || [[ ! -d "$_SCHRODINGER_HOME" ]]; then
        return 1
    fi

    for dir in $(find "$_SCHRODINGER_HOME" -maxdepth 1 -type d -name "[0-9][0-9][0-9][0-9]-[0-9]" 2>/dev/null); do
        local alias_name=$(basename "$dir")
        local short_alias_name=${alias_name:2}
        alias $short_alias_name="_select_build $alias_name"
    done

    if [[ -d "$_SCHRODINGER_HOME/latest" ]]; then
        alias latest="_select_build latest"
    fi
}
_create_release_aliases

function _launch_schrodinger_app() {
    local app_name=$1

    if [[ -z "$SCHRODINGER" ]]; then
        echo "Error: SCHRODINGER is not set. Please run an alias like 'latest' or '26-2' first."
        return 1
    fi

    local os_name=$(uname -s)
    if [[ "$os_name" == "Darwin" ]]; then
        "${SCHRODINGER}/${app_name}" -console
    elif [[ "$os_name" == "Linux" ]]; then
        "${SCHRODINGER}/${app_name}"
    elif [[ "$os_name" =~ "MINGW" || "$os_name" =~ "CYGWIN" ]]; then
        "${SCHRODINGER}/${app_name}_console.exe"
    else
        echo "Error: Unknown OS"
    fi
}

# --- Schrodinger App Aliases ---
alias maestro="_launch_schrodinger_app maestro"
alias matsci="_launch_schrodinger_app materials"
alias srun='"${SCHRODINGER}/run"'
alias jsc='"${SCHRODINGER}/jsc"'
alias jws='"${SCHRODINGER}/jws"'

# --- Navigation Aliases ---
alias src='cd "$SCHRODINGER_SRC"'
alias mm='cd "${SCHRODINGER_SRC}/mmshare"'
alias ts='cd "${SCHRODINGER_SRC}/torchSANI"'
alias tsv='cd "${SCHRODINGER_TORCHSANI_VALIDATIONS}"'
alias bld='cd "$SCHRODINGER"'
alias mmb='cd "${SCHRODINGER}"/mmshare-v*'
alias tsb='cd "${SCHRODINGER}/torchSANI"'

# --- Build Execution Aliases ---
alias buildenv='source "$SCHRODINGER_SRC/mmshare/build_env"'
alias mmshare='make -C "$SCHRODINGER"/mmshare-v*/ python'
alias rocky='docker run --rm -it \
  --mount type=bind,source=/scr,target=/scr \
  --mount type=bind,source=/etc/machine-id,target=/etc/machine-id,readonly \
  --mount type=bind,source=/home/dwivedi,target=/home/dwivedi \
  --env SCHRODINGER_BUILD_ENVIRONMENT= \
  --env SCHRODINGER_LICENSE_SERVERS= \
  --env SCHROD_LICENSE_FILE= \
  --volume /var/run/docker.sock:/var/run/docker.sock \
  --net=host \
  --memory=32.8g \
  --memory-swap=-1 \
  rocky8-build-dwivedi /bin/bash --login'

# --- SSH Aliases ---
alias ada="ssh ewr-ada-sub-lv01.hpc.schrodinger.com"
alias rtx="ssh 172.22.86.161"
alias devbox="gcloud compute ssh kinshuk.dwivedi@devbox-e494055d-ubuntu-24-04 --zone=asia-south1-a --project=devbox-manager-production --tunnel-through-iap"
alias chucky="ssh dwivedi@chucky.stg.schrodinger.com"

# --- Git & Basic Aliases ---
alias gs="git status"
alias ga="git add ."
alias gc="git commit -m "
alias gpom="git pull origin master"
alias gcom="git checkout master"
alias gco="git checkout "
alias gcob="git checkout -b "
alias gpo="git pull origin "
alias cl="clear"

# --- Claude Tools ---
function c-link() {
  local VAULT_INSTRUCTIONS="$HOME/Documents/Obsidian Vault/CLAUDE.md"
  if [ ! -f "./CLAUDE.md" ]; then
    echo "🔗 Linking Work Brain instructions..."
    ln -s "$VAULT_INSTRUCTIONS" ./CLAUDE.md
  else
    echo "🧠 Instructions already present."
  fi
}
alias claude="c-link && claude"

# --- ZSH Plugins (Bash Equivalents) ---
# fzf keybindings (bash syntax)
if command -v fzf &> /dev/null; then
    eval "$(fzf --bash 2>/dev/null || echo '')"
fi

# Note: zsh-autosuggestions is native to ZSH only, so it is omitted from this bash script.

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

```
