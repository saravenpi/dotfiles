# shellcheck shell=bash disable=SC1091
export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

if [ -f "$HOME/.variables" ]; then
    . "$HOME/.variables"
fi

if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

# brew shellenv prepends Homebrew, so put the Nix profiles back in front:
# packages declared in flake.nix win over a brew copy of the same tool.
for nix_dir in "$HOME/.local/state/kit/nix-profile/bin" /run/current-system/sw/bin \
    "/etc/profiles/per-user/${USER:-}/bin" "$HOME/.nix-profile/bin"; do
    [ -d "$nix_dir" ] && PATH="$nix_dir:$PATH"
done
unset nix_dir

if command -v mise >/dev/null 2>&1; then
    eval "$(mise activate zsh)"
fi

# Sway is the Wayland session on Linux only; macOS has no /dev/tty1.
if [ "$(uname -s)" = "Linux" ] && [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] \
    && [ "$(tty 2>/dev/null)" = "/dev/tty1" ]; then
    export WLR_RENDERER=pixman
    export LIBGL_ALWAYS_SOFTWARE=1
    exec dbus-run-session sway
fi
