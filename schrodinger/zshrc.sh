# If you come from bash you might have to change your $PATH.
# export PATH=$HOME/bin:$HOME/.local/bin:/usr/local/bin:$PATH

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git)

source $ZSH/oh-my-zsh.sh

export SCHRODINGER="/Users/dwivedi/builds/latest/build/"
export SCHRODINGER_SRC="/Users/dwivedi/builds/latest/source"
export _SCHRODINGER_HOME="$HOME/builds"
export SCHRODINGER_CCACHE_MAX_SIZE=8GB
export TORCHSANI="${SCHRODINGER_SRC}/torchSANI"
export SCHRODINGER_TORCHSANI_VALIDATIONS="/Users/dwivedi/torchSANI_validations"

#navigation source
alias src='cd $SCHRODINGER_SRC'
alias mm='cd ${SCHRODINGER_SRC}/mmshare'
alias ts='cd ${SCHRODINGER_SRC}/torchSANI'
alias tsv='cd ${SCHRODINGER_TORCHSANI_VALIDATIONS}'

#navigation build
alias bld='cd $SCHRODINGER'
alias mmb='cd ${SCHRODINGER}/mmshare-v*'
alias tsb='cd ${SCHRODINGER}/torchSANI'

# Schrodinger command
alias srun='${SCHRODINGER}/run'
alias jsc='${SCHRODINGER}/jsc'  # Job Server Client
alias jws='${SCHRODINGER}/jws'  # Web Services

function _select_build() {
    # 1. Check if a build name was passed
    if [[ -z "$1" ]]; then
        echo "Error: Build is not specified. Usage: _select_build <branch_name>"
        return 1
    fi

    # 2. Set the environment variables based on the build name
    local branch=$1
    export SCHRODINGER_SRC="$_SCHRODINGER_HOME/$branch/source"
    export SCHRODINGER="$_SCHRODINGER_HOME/$branch/build"
    export TORCHSANI="$SCHRODINGER_SRC/torchSANI"

    # 3. Print the result
    echo "SCHRODINGER_SRC is set to $SCHRODINGER_SRC"
    echo "SCHRODINGER is set to $SCHRODINGER"
    echo "TORCHSANI is set to $TORCHSANI"
}


# Create aliases for available releases in $_SCHRODINGER_HOME. (2024-1 -> 24-1)
# Usage: _create_release_aliases
function _create_release_aliases() {
    # 1. Safety Check: Ensure the home directory variable is actually set
    if [[ -z "$_SCHRODINGER_HOME" ]] || [[ ! -d "$_SCHRODINGER_HOME" ]]; then
        echo "Error: \$_SCHRODINGER_HOME is either not set or is not a valid directory."
        return 1
    fi

    # 2. Handle the standard numbered releases (e.g., 2024-1 -> 24-1)
    # Notice the quotes around "$_SCHRODINGER_HOME" to prevent the find error
    for dir in $(find "$_SCHRODINGER_HOME" -maxdepth 1 -type d -name "[0-9][0-9][0-9][0-9]-[0-9]"); do
        local alias_name=$(echo $dir | awk -F'/' '{print $NF}')
        local short_alias_name=${alias_name:2}
        alias $short_alias_name="_select_build $alias_name"
    done

    # 3. Handle the 'latest' release specifically
    if [[ -d "$_SCHRODINGER_HOME/latest" ]]; then
        alias latest="_select_build latest"
    fi
}

_create_release_aliases



# Unified launcher for Schrodinger applications
function _launch_schrodinger_app() {
    local app_name=$1

    # 1. Ensure SCHRODINGER is actually set
    if [[ -z "$SCHRODINGER" ]]; then
        echo "Error: SCHRODINGER is not set. Please run an alias like 'latest' or '26-2' first."
        return 1
    fi

    # 2. Detect OS and launch with the correct flags
    local os_name=$(uname -s)
    
    if [[ "$os_name" == "Darwin" ]]; then
        # macOS: Needs -console flag
        "${SCHRODINGER}/${app_name}" -console
    elif [[ "$os_name" == "Linux" ]]; then
        # Linux: Just the app name
        "${SCHRODINGER}/${app_name}"
    elif [[ "$os_name" =~ "MINGW" || "$os_name" =~ "CYGWIN" ]]; then
        # Windows: Needs _console.exe appended
        "${SCHRODINGER}/${app_name}_console.exe"
    else
        echo "Error: Unknown OS"
    fi
}

# 3. Create the simple commands using the helper function above
alias maestro="_launch_schrodinger_app maestro"
alias matsci="_launch_schrodinger_app materials"


#ssh
alias ada="ssh ewr-ada-sub-lv01.hpc.schrodinger.com"
alias rtx="ssh 172.22.86.161"
alias devbox="gcloud compute ssh kinshuk.dwivedi@devbox-e494055d-ubuntu-24-04 --zone=asia-south1-a --project=devbox-manager-production --tunnel-through-iap"
alias chucky="ssh dwivedi@chucky.stg.schrodinger.com"

#github alias
alias gs="git status"
alias ga="git add ."
alias gc="git commit -m "
alias gpom="git pull origin master"
alias gcom="git checkout master"
alias gco="git checkout "
alias gcob="git checkout -b "
alias gpo="git pull origin "

#basic commands
alias cl="clear"

#set the env for build
alias buildenv="source $SCHRODINGER_SRC/mmshare/build_env"

#make mmshare 
alias mmshare="make -C $SCHRODINGER/mmshare-v*/ python"

#setting the knowledge brain
# Auto-link Claude Instructions
function c-link() {
  local VAULT_INSTRUCTIONS="/Users/dwivedi/Documents/Obsidian Vault/CLAUDE.md"
  if [ ! -f "./CLAUDE.md" ]; then
    echo "🔗 Linking Work Brain instructions..."
    ln -s "$VAULT_INSTRUCTIONS" ./CLAUDE.md
  else
    echo "🧠 Instructions already present."
  fi
}

alias claude="c-link && claude"

# Set up fzf key bindings and fuzzy completion
source <(fzf --zsh)
#for the auto suggestions
source $(brew --prefix)/share/zsh-autosuggestions/zsh-autosuggestions.zsh

. "$HOME/.local/bin/env"

# >>> claude-setup >>>
export PATH="$HOME/.local/bin:$PATH"
# <<< claude-setup <<<

