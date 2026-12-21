#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

# Set to superior editing mode
set -o vi

# keybinds
bind -x '"\C-l":clear'
# ~~~~~~~~~~~~~~~ Environment Variables ~~~~~~~~~~~~~~~~~~~~~~~~

export VISUAL=nvim
export EDITOR=nvim

# config
if [[ "$OSTYPE" == darwin* ]]; then
  export BROWSER="open"
else
  export BROWSER="xdg-open"
fi

# directories
export REPOS="$HOME/warzone/repos"
export GITUSER="arun-var"
export GHREPOS="$REPOS/github.com/$GITUSER"
# Follow the ~/.bashrc symlink, so the repo can live anywhere
DOTFILES="$(readlink "${BASH_SOURCE[0]}")"
export DOTFILES="${DOTFILES%/*}"
export LAB="$GHREPOS/lab"
export SCRIPTS="$DOTFILES/scripts"

# Go related. In general all executables and scripts go in .local/bin
export GOBIN="$HOME/.local/bin"
export GOPRIVATE="github.com/$GITUSER/*,gitlab.com/$GITUSER/*"
export GOPATH="$HOME/go"

# get rid of mail notifications on MacOS
unset MAILCHECK

# ~~~~~~~~~~~~~~~ Path configuration ~~~~~~~~~~~~~~~~~~~~~~~~

# Prepended, so the versions installed by setup win over the system ones
case ":$PATH:" in
*":$HOME/.local/bin:$SCRIPTS:"*) ;;
*) export PATH="$HOME/.local/bin:$SCRIPTS:$PATH" ;;
esac

# ~~~~~~~~~~~~~~~ History ~~~~~~~~~~~~~~~~~~~~~~~~

export HISTFILE=~/.histfile
export HISTSIZE=25000
export SAVEHIST=25000
export HISTCONTROL=ignorespace

# ~~~~~~~~~~~~~~~ Functions ~~~~~~~~~~~~~~~~~~~~~~~~

# This function is stolen from rwxrob

clone() {
  local repo="$1" user
  local repo="${repo#https://github.com/}"
  local repo="${repo#git@github.com:}"
  if [[ $repo =~ / ]]; then
    user="${repo%%/*}"
  else
    user="$GITUSER"
    [[ -z "$user" ]] && user="$USER"
  fi
  local name="${repo##*/}"
  local userd="$REPOS/github.com/$user"
  local path="$userd/$name"
  [[ -d "$path" ]] && cd "$path" && return
  mkdir -p "$userd"
  cd "$userd"
  echo gh repo clone "$user/$name" -- --recurse-submodule
  gh repo clone "$user/$name" -- --recurse-submodule
  cd "$name"
} && export -f clone

# ~~~~~~~~~~~~~~~ SSH ~~~~~~~~~~~~~~~~~~~~~~~~

# macOS and most Linux desktops already provide an agent. Otherwise share a
# single one between all shells.
if [[ -z "$SSH_AUTH_SOCK" && "$OSTYPE" == linux* && -n "$XDG_RUNTIME_DIR" ]]; then
  if ! pgrep -u "$USER" -x ssh-agent >/dev/null || [[ ! -f "$XDG_RUNTIME_DIR/ssh-agent.env" ]]; then
    (umask 077 && ssh-agent -s >"$XDG_RUNTIME_DIR/ssh-agent.env")
  fi
  source "$XDG_RUNTIME_DIR/ssh-agent.env" >/dev/null
fi

# Add the key once, when the agent has none (ssh-add -l exits with 1)
if [[ -f ~/.ssh/id_rsa ]]; then
  ssh-add -l &>/dev/null
  [[ $? == 1 ]] && ssh-add -q ~/.ssh/id_rsa
fi

# ~~~~~~~~~~~~~~~ Prompt ~~~~~~~~~~~~~~~~~~~~~~~~

# Moved to starship 20-03-2024 for all my prompt needs.

command -v starship >/dev/null && eval "$(starship init bash)"

# ~~~~~~~~~~~~~~~ Completion ~~~~~~~~~~~~~~~~~~~~~~~~

for completion in \
  "$HOMEBREW_PREFIX/etc/profile.d/bash_completion.sh" \
  /usr/share/bash-completion/bash_completion; do
  [[ -r "$completion" ]] && source "$completion" && break
done
unset completion

# ~~~~~~~~~~~~~~~ Aliases ~~~~~~~~~~~~~~~~~~~~~~~~

alias v=nvim
alias vim=nvim

# cd
alias ..="cd .."
#alias scripts='cd $SCRIPTS'

# Repos

alias dot='cd $DOTFILES'
alias repos='cd $REPOS'
#alias ghrepos='cd $GHREPOS'
#alias cdgo='cd $GHREPOS/go/'

alias c="clear"

# ls
if [[ "$OSTYPE" == darwin* ]]; then
  alias ls='ls -G'
else
  alias ls='ls --color=auto'
fi
alias ll='ls -la'
# alias la='exa -laghm@ --all --icons --git --color=always'
alias la='ls -lathr'

# finds all files recursively and sorts by last modification, ignore hidden files
alias lastmod='find . -type f -not -path "*/\.*" -exec ls -lrt {} +'

#alias sv='sudoedit'
alias t='tmux'
#alias e='exit'

# git
#alias gp='git pull'
#alias gs='git status'
#alias lg='lazygit'

# ricing
#alias et='v ~/.config/awesome/themes/powerarrow/theme-personal.lua'
#alias ett='v ~/.config/awesome/themes/powerarrow-dark/theme-personal.lua'
#alias er='v ~/.config/awesome/rc.lua'
#alias eb='v ~/.bashrc'
#alias ev='cd ~/.config/nvim/ && v init.lua'
alias sbr='source ~/.bashrc'
#alias s='startx'

# terraform
#alias tf='terraform'
#alias tp='terraform plan'

# kubectl
alias k='kubectl'
if command -v kubectl >/dev/null; then
  source <(kubectl completion bash)
  complete -o default -F __start_kubectl k
fi
alias kgp='kubectl get pods'
#alias kc='kubectx'
#alias kn='kubens'

#alias kcs='kubectl config use-context admin@homelab-staging'
#alias kcp='kubectl config use-context admin@homelab-production'

# flux
#source <(flux completion bash)
#alias fgk='flux get kustomizations'

# completions
#source <(talosctl completion bash)
#source <(cilium completion bash)
#source <(devpod completion bash)

# fzf aliases
# use fp to do a fzf search and preview the files
alias fp="fzf --preview 'bat --style=numbers --color=always --line-range :500 {}'"
# search for a file with fzf and open it in vim
#alias vf='v $(fp)'

# ~~~~~~~~~~~~~~~ Tool integration ~~~~~~~~~~~~~~~~~~~~~~~~

command -v fzf >/dev/null && eval "$(fzf --bash)"
command -v direnv >/dev/null && eval "$(direnv hook bash)"

# Machine-specific settings that don't belong in the repo
[[ -f "$HOME/.privaterc" ]] && source "$HOME/.privaterc"

# Only needed for npm install on WSL
#export NVM_DIR="$HOME/.config/nvm"
#[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"                   # This loads nvm
#[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion" # This loads nvm bash_completion
