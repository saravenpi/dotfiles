# shellcheck shell=bash disable=SC1090,SC1091
export BASH_CONF="bash_profile"
export PATH="$HOME/.local/bin:$PATH"

if [ -f "$HOME/.variables" ]; then
    . "$HOME/.variables"
fi

[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
[[ -x /usr/local/bin/brew ]] && eval "$(/usr/local/bin/brew shellenv)"

# brew shellenv prepends Homebrew, so put the Nix profiles back in front:
# the kit profile is listed last, so the loop prepends it first and packages
# declared in kit.yml win over a brew or flake copy of the same tool.
for nix_dir in "$HOME/.nix-profile/bin" "/etc/profiles/per-user/${USER:-}/bin" \
    /run/current-system/sw/bin "$HOME/.local/state/kit/nix-profile/bin"; do
    [ -d "$nix_dir" ] && PATH="$nix_dir:$PATH"
done
unset nix_dir
[[ -s ~/.bashrc ]] && source ~/.bashrc
export BASH_SILENCE_DEPRECATION_WARNING=1
command -v fzf >/dev/null 2>&1 && eval "$(fzf --bash)"
[ -s "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Sway is the Wayland session on Linux only; macOS has no /dev/tty1.
if [ "$(uname -s)" = "Linux" ] && [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] \
    && [ "$(tty 2>/dev/null)" = "/dev/tty1" ]; then
    exec sway
fi
