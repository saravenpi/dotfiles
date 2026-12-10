#!/bin/sh
#
# Dotfiles installer.
#
# Reuses (or clones) the dotfiles repository at ~/.dotfiles, installs Nix when
# it is missing, and switches the configuration in flake.nix. home-manager
# installs the programs and links every package into $HOME; a file it would
# replace is renamed with an .hm-backup suffix, never deleted.


set -eu
# Ubuntu's dash treats `set` as a special builtin: an unsupported `-o
# pipefail` aborts the shell even behind `|| true`. Probe it in a subshell so
# the failure is contained, then enable it only where it exists.
# shellcheck disable=SC3040
if (set -o pipefail) 2>/dev/null; then
    set -o pipefail
fi

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m'

BACKUP_DIR="$HOME/.config/config.old.$(date +%Y%m%d_%H%M%S)"
DOTFILES_LINK="$HOME/.dotfiles"
DOTFILES_REPO="https://forge.facile.studio/yann/dotfiles"

SOURCE_DIR=""

info() {
    printf '%b::  %s%b\n' "${BLUE}" "$*" "${NC}"
}

success() {
    printf '%b  + %s%b\n' "${GREEN}" "$*" "${NC}"
}

warn() {
    printf '%b  ! %s%b\n' "${YELLOW}" "$*" "${NC}"
}

error() {
    printf '%b  x %s%b\n' "${RED}" "$*" "${NC}"
}

show_banner() {
    printf '%b' "${CYAN}"
    printf ' /\\_/\\\n'
    printf '( o.o )\n'
    printf ' > ^ <\n'
    printf '%b' "${NC}"
    printf '%b=======================================%b\n' "${WHITE}" "${NC}"
    printf '%b    Dotfiles Configuration Installer%b\n' "${WHITE}" "${NC}"
    printf '%b    by @saravenpi%b\n' "${WHITE}" "${NC}"
    printf '%b=======================================%b\n\n' "${WHITE}" "${NC}"
}

command_exists() {
    command -v "$1" >/dev/null 2>&1
}

check_dependencies() {
    info "Checking dependencies..."

    missing_deps=""

    command_exists git || missing_deps="$missing_deps git"
    command_exists curl || missing_deps="$missing_deps curl"

    if [ -n "$missing_deps" ]; then
        error "Missing required dependencies:${missing_deps}"
        printf '\n%bPlease install the missing dependencies first:%b\n' "${YELLOW}" "${NC}"
        printf '%bSee installation instructions at: https://forge.facile.studio/yann/dotfiles#requirements%b\n' "${WHITE}" "${NC}"
        exit 1
    fi

    success "All dependencies are installed"
}

# The links home-manager creates point into ~/.dotfiles, so the checkout lives
# there: a clone, or a symlink to one. It is fast-forwarded when present and
# cloned when missing. A checkout elsewhere is refused rather than linked from,
# and anything else at ~/.dotfiles is moved aside before the clone.
resolve_source() {
    if [ -d "$DOTFILES_LINK/.git" ]; then
        SOURCE_DIR="$DOTFILES_LINK"
        info "Using checkout: $SOURCE_DIR"
        update_repo
        return 0
    fi

    script_dir="$(cd -- "$(dirname -- "$0")" && pwd -P)"
    if [ -f "$script_dir/flake.nix" ] && [ -f "$script_dir/install.sh" ]; then
        error "This checkout is at $script_dir, but the links point at $DOTFILES_LINK"
        printf '%bMove it there, then run %s/install.sh%b\n' "${YELLOW}" "$DOTFILES_LINK" "${NC}"
        exit 1
    fi

    if [ -e "$DOTFILES_LINK" ] || [ -L "$DOTFILES_LINK" ]; then
        mkdir -p -- "$BACKUP_DIR"
        mv -- "$DOTFILES_LINK" "$BACKUP_DIR/.dotfiles-pre-existing"
        warn "Existing $DOTFILES_LINK moved to $BACKUP_DIR/.dotfiles-pre-existing"
    fi

    info "Cloning dotfiles into $DOTFILES_LINK"
    if git clone "$DOTFILES_REPO" "$DOTFILES_LINK"; then
        SOURCE_DIR="$DOTFILES_LINK"
        success "Repository cloned"
    else
        error "Failed to clone dotfiles repository"
        exit 1
    fi
}

# Fast-forward an existing checkout. A failed update is not fatal: the local
# copy is still usable.
update_repo() {
    git -C "$SOURCE_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1 || return 0

    info "Updating repository..."
    if git -C "$SOURCE_DIR" pull --ff-only; then
        success "Repository updated"
    else
        warn "Could not update the repository, using the local copy as-is"
    fi
}

# Materialize git submodules. The zsh-autosuggestions plugin lives in one, so
# a fresh clone would otherwise be missing it.
init_submodules() {
    [ -f "$SOURCE_DIR/.gitmodules" ] || return 0

    if ! git -C "$SOURCE_DIR" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        return 0
    fi

    info "Initializing submodules..."
    if git -C "$SOURCE_DIR" submodule update --init --recursive; then
        success "Submodules ready"
    else
        warn "Could not initialize submodules"
    fi
}

# Locate a CLI on PATH, or in ~/.local/bin (where the installer drops it)
# before the shell has been reloaded and picked up the new PATH.
tool_bin() {
    if command_exists "$1"; then
        command -v "$1"
    elif [ -x "$HOME/.local/bin/$1" ]; then
        printf '%s\n' "$HOME/.local/bin/$1"
    fi
}

# Locate nix on PATH, or in the profiles the official installer writes, since
# a fresh install is not on PATH until the shell is reloaded.
nix_bin() {
    if command_exists nix; then
        command -v nix
    elif [ -x /nix/var/nix/profiles/default/bin/nix ]; then
        printf '%s\n' /nix/var/nix/profiles/default/bin/nix
    elif [ -x "$HOME/.nix-profile/bin/nix" ]; then
        printf '%s\n' "$HOME/.nix-profile/bin/nix"
    fi
}

# Plain Termux, as opposed to the Nix-on-Droid app, which has no PREFIX there.
is_termux() {
    case "${PREFIX:-}" in
        */com.termux/*) return 0 ;;
    esac
    return 1
}

# Install Nix with the official installer when it is missing. It asks for sudo
# and, on macOS, creates an APFS volume for /nix. A machine without
# systemd (Alpine with OpenRC, containers) gets a single-user install, because
# the installer only knows how to run the daemon under systemd or launchd.
install_nix() {
    [ -n "$(nix_bin)" ] && return 0

    if is_termux; then
        error "Termux cannot run Nix: install the Nix-on-Droid app and run this installer inside it"
        return 1
    fi

    for util in curl tar xz; do
        if ! command_exists "$util"; then
            error "The Nix installer needs $util; install it, then re-run the installer"
            return 1
        fi
    done

    mode="--no-daemon"
    if [ "$(uname -s)" = "Darwin" ] || [ -d /run/systemd/system ]; then
        mode="--daemon"
    fi

    nix_installer="$(mktemp)"
    if ! curl -fsSL https://nixos.org/nix/install -o "$nix_installer"; then
        rm -f -- "$nix_installer"
        error "Could not download the Nix installer"
        return 1
    fi

    info "Installing Nix ($mode)..."
    if sh "$nix_installer" "$mode" --yes --no-channel-add; then
        rm -f -- "$nix_installer"
        success "Installed Nix"
    else
        rm -f -- "$nix_installer"
        error "Failed to install Nix"
        return 1
    fi
}

# Turn on flakes for this user. The official installer leaves them off, and
# the switch below and every later rebuild need them.
enable_flakes() {
    conf="$HOME/.config/nix/nix.conf"
    if [ -f "$conf" ] && grep -q '^experimental-features' "$conf"; then
        return 0
    fi

    mkdir -p -- "$(dirname -- "$conf")"
    printf 'experimental-features = nix-command flakes\n' >>"$conf"
    info "Enabled flakes in $conf"
}

# Install the packages and links declared in flake.nix. Nix-on-Droid and Macs with their
# own nix-darwin configuration switch the whole system; every other machine
# gets the standalone home-manager configuration for its platform. The
# nix-darwin and home-manager CLIs come from the flake's lock, so they always
# match the modules.
apply_nix() {
    nix="$(nix_bin)"
    [ -n "$nix" ] || return 1

    if command_exists nix-on-droid; then
        info "Switching the Nix-on-Droid configuration..."
        nix-on-droid switch --flake "$SOURCE_DIR" || return 1
        success "Nix-on-Droid configuration applied"
        return 0
    fi

    if [ "$(uname -s)" = "Darwin" ]; then
        host="$(scutil --get LocalHostName 2>/dev/null || hostname -s)"
        darwin_hosts="$("$nix" eval --json "$SOURCE_DIR#darwinConfigurations" --apply builtins.attrNames)" || return 1
        if printf '%s\n' "$darwin_hosts" | grep -q "\"$host\""; then
            info "Switching the nix-darwin configuration for $host (asks for sudo)..."
            sudo "$nix" run --inputs-from "$SOURCE_DIR" nix-darwin -- switch --flake "$SOURCE_DIR#$host" || return 1
            success "nix-darwin configuration applied"
            return 0
        fi
    fi

    system="$("$nix" eval --impure --raw --expr builtins.currentSystem)" || return 1
    info "Applying the home-manager configuration for $system..."
    "$nix" run --inputs-from "$SOURCE_DIR" home-manager -- \
        switch --flake "$SOURCE_DIR#$system" --impure -b hm-backup || return 1
    success "home-manager configuration applied"
}

# Install kit when it is missing, then install the Facile tools the shell
# config calls. kit sync installs what ~/.config/kit/kit.yml lists; kit add
# then covers tiroir, palette, poke and nuage on a machine whose list lacks them. kit
# add rebuilds a tool even when it is installed, so only missing ones are added.
install_kit() {
    kit="$(tool_bin kit)"

    if [ -z "$kit" ]; then
        kit_installer="$(mktemp)"
        if ! curl -fsSL https://forge.facile.studio/FacileStudio/kit/raw/branch/main/install.sh -o "$kit_installer"; then
            rm -f -- "$kit_installer"
            warn "Could not download the kit installer"
            return 0
        fi

        info "Installing kit..."
        if sh "$kit_installer" --no-path; then
            rm -f -- "$kit_installer"
            kit="$(tool_bin kit)"
            success "Installed kit into $HOME/.local/bin"
        else
            rm -f -- "$kit_installer"
            warn "Failed to install kit"
            return 0
        fi
    fi

    [ -n "$kit" ] || return 0

    if [ -f "$HOME/.config/kit/kit.yml" ]; then
        "$kit" sync || warn "kit could not install everything on its list"
    fi

    missing_tools=""
    for tool in tiroir palette poke nuage; do
        [ -n "$(tool_bin "$tool")" ] || missing_tools="$missing_tools $tool"
    done
    if [ -n "$missing_tools" ]; then
        info "Installing Facile tools:$missing_tools"
        # shellcheck disable=SC2086
        "$kit" add $missing_tools || warn "Some Facile tools could not be installed"
    fi

    palette_cmd="$(tool_bin palette)"
    palette_cfg="$HOME/.config/palette/config.yml"
    [ -f "$palette_cfg" ] || palette_cfg="$HOME/.palette.yml"
    if [ -n "$palette_cmd" ] && [ -f "$palette_cfg" ]; then
        "$palette_cmd" sync --no-reload >/dev/null 2>&1 || true
    fi
}

# Store one documented environment default in tiroir when the key is missing.
# An existing value is never replaced: the store belongs to the user, and the
# installer only fills the gaps a fresh machine starts with.
seed_tiroir_default() {
    tiroir_bin="$1"
    key="$2"
    value="$3"

    if "$tiroir_bin" get "$key" >/dev/null 2>&1; then
        return 0
    fi

    if "$tiroir_bin" set "$key" "$value" >/dev/null 2>&1; then
        info "Set tiroir default: $key"
        tiroir_seeded=$((tiroir_seeded + 1))
    else
        warn "Could not set tiroir default: $key"
    fi
}

# Seed the paths and editor the aliases read with the same defaults the shell
# settings fall back to, so a fresh install has working aliases without
# hand-editing the store. SCHOOL and NTFY_SH have no default: only the user can
# choose a school directory or an ntfy topic.
seed_tiroir_defaults() {
    tiroir_bin="$(tool_bin tiroir)"
    if [ -z "$tiroir_bin" ]; then
        warn "tiroir not available, skipping environment defaults"
        return 0
    fi

    info "Seeding tiroir environment defaults..."
    tiroir_seeded=0
    seed_tiroir_default "$tiroir_bin" DOTFILES "$SOURCE_DIR"
    seed_tiroir_default "$tiroir_bin" WORKSPACE "$HOME/Code"
    seed_tiroir_default "$tiroir_bin" WORKSPACE_PRO "$HOME/Code/Facile"
    seed_tiroir_default "$tiroir_bin" NUAGE "$HOME/Nuage"
    seed_tiroir_default "$tiroir_bin" PORTALS "$HOME/Portals"
    seed_tiroir_default "$tiroir_bin" HARNESS "bulle"
    seed_tiroir_default "$tiroir_bin" EDITOR "nvim"
    seed_tiroir_default "$tiroir_bin" MYBINS "$HOME/mybins"
    seed_tiroir_default "$tiroir_bin" XDG_CONFIG_HOME "${XDG_CONFIG_HOME:-$HOME/.config}"

    if [ "$tiroir_seeded" -gt 0 ]; then
        success "Seeded $tiroir_seeded tiroir default(s)"
    else
        info "tiroir already holds every default"
    fi
}

# Point the Nuage personal space at $NUAGE so the synced folder and the shell
# variables cannot disagree. A config that already lists spaces is left alone:
# setting `spaces` replaces the whole map, which would drop the other spaces.
configure_nuage() {
    nuage_bin="$(tool_bin nuage)"
    tiroir_bin="$(tool_bin tiroir)"
    [ -n "$nuage_bin" ] && [ -n "$tiroir_bin" ] || return 0

    if "$nuage_bin" config show 2>/dev/null | grep -q '^spaces:'; then
        return 0
    fi

    nuage_dir="$("$tiroir_bin" get NUAGE 2>/dev/null || true)"
    [ -n "$nuage_dir" ] || return 0

    if "$nuage_bin" config set spaces "{personal: '$nuage_dir'}" --yaml >/dev/null 2>&1; then
        success "Pointed the Nuage personal space at $nuage_dir"
    else
        warn "Could not set the Nuage personal space"
    fi
}

# The installer links the zsh configuration but never changes the login shell:
# chsh authenticates over PAM, so it either blocks on a password or fails with
# stdin closed, and BusyBox ships no chsh at all. Setting the shell stays a
# manual step, so point at it once at the end when it is still not done.
warn_login_shell() {
    login_shell="${SHELL:-}"

    if command_exists getent; then
        passwd_entry="$(getent passwd "$(id -un)" 2>/dev/null || true)"
        if [ -n "$passwd_entry" ]; then
            login_shell="${passwd_entry##*:}"
        fi
    fi

    case "$login_shell" in
        */zsh | zsh) return 0 ;;
    esac

    zsh_path="$(command -v zsh 2>/dev/null || true)"
    if [ -z "$zsh_path" ]; then
        warn "zsh is not installed; install it, then set it as your login shell with chsh"
        return 0
    fi

    warn "zsh is not your login shell (current: ${login_shell:-unknown}); run: chsh -s $zsh_path"
}

# Show installation summary
show_summary() {
    printf '\n%bDotfiles installation completed successfully!%b\n\n' "${GREEN}" "${NC}"

    printf '%bInstallation Details:%b\n' "${WHITE}" "${NC}"
    printf '  %b-%b Source:      %s\n' "${CYAN}" "${NC}" "$SOURCE_DIR"
    printf '  %b-%b Backups:     files home-manager replaced end in .hm-backup\n' "${CYAN}" "${NC}"
    printf '  %b-%b Install time: %s\n' "${CYAN}" "${NC}" "$(date)"

    printf '\n%bAfter editing the repository:%b\n' "${WHITE}" "${NC}"
    printf '  %b-%b Edited a config file: nothing to do, the links point at the checkout\n' "${CYAN}" "${NC}"
    printf '  %b-%b Added a file or package: re-run %b~/.dotfiles/install.sh%b to switch\n' "${CYAN}" "${NC}" "${YELLOW}" "${NC}"

    printf '\n%bNext Steps:%b\n' "${WHITE}" "${NC}"
    printf '  %b1.%b Restart your terminal or run: %bsource ~/.bashrc%b (or ~/.zshrc)\n' "${CYAN}" "${NC}" "${YELLOW}" "${NC}"
    printf '  %b2.%b Sign in and pull your notes and wallpapers: %bnuage login && nuage sync%b\n' "${CYAN}" "${NC}" "${YELLOW}" "${NC}"
    printf '  %b3.%b Install optional GUI apps as needed\n' "${CYAN}" "${NC}"
    printf '  %b4.%b See README for program installation links\n' "${CYAN}" "${NC}"

    warn_login_shell

    printf '\n%bReport issues at:%b\n' "${WHITE}" "${NC}"
    printf '  %bhttps://forge.facile.studio/yann/dotfiles/issues%b\n' "${BLUE}" "${NC}"
    printf '%b=======================================%b\n' "${WHITE}" "${NC}"

    # `welcome` is an optional command the user may provide; show it when it
    # is on PATH. Never source ~/.functions here: it is a bash file and this
    # script runs under sh + ``set -eu``, where sourcing it aborts the run.
    if command_exists welcome; then
        welcome
    fi
}

# Main installation flow
main() {
    show_banner

    check_dependencies

    # tmux-yank needs a clipboard helper. Distributions almost always ship one,
    # so this only warns about the requirement - the installer never touches the
    # system package manager.
    if ! command_exists pbcopy && ! command_exists wl-copy \
        && ! command_exists xclip && ! command_exists xsel; then
        warn "tmux-yank needs a clipboard helper (pbcopy on macOS, wl-clipboard on Wayland, xclip or xsel on X11)"
    fi

    resolve_source
    init_submodules

    install_nix || exit 1
    enable_flakes
    apply_nix || { error "Switching the Nix configuration failed"; exit 1; }
    install_kit
    seed_tiroir_defaults
    configure_nuage

    show_summary

    success "Installation completed successfully!"
}

main "$@"
