# Homebrew, on Apple Silicon or Intel Macs
if [[ "$OSTYPE" == darwin* ]]; then
  for brew in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    [[ -x "$brew" ]] && eval "$("$brew" shellenv)" && break
  done
  unset brew
fi

export XDG_CONFIG_HOME="$HOME/.config"

# Nix
[[ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]] && source "$HOME/.nix-profile/etc/profile.d/nix.sh"

[[ -r ~/.bashrc ]] && source ~/.bashrc
