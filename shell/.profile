export PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"

if [ -f "$HOME/.variables" ]; then
    # shellcheck source=/dev/null
    . "$HOME/.variables"
fi

for nix_dir in "$HOME/.nix-profile/bin" "/etc/profiles/per-user/${USER:-}/bin" \
    /run/current-system/sw/bin "$HOME/.local/state/kit/nix-profile/bin"; do
    [ -d "$nix_dir" ] && PATH="$nix_dir:$PATH"
done
unset nix_dir

# Sway is the Wayland session on Linux only; macOS has no /dev/tty1.
if [ "$(uname -s)" = "Linux" ] && [ -z "$DISPLAY" ] && [ -z "$WAYLAND_DISPLAY" ] \
    && [ "$(tty 2>/dev/null)" = "/dev/tty1" ]; then
    export WLR_RENDERER=pixman
    export LIBGL_ALWAYS_SOFTWARE=1
    exec dbus-run-session sway
fi
