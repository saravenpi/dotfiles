#!/bin/sh
#
# Dotfiles installer.
#
# Reuses (or clones) the dotfiles repository and symlinks every package into
# $HOME using ./scripts/scripts/tido (installed as `tido`), a dependency-free
# replacement for GNU Stow. Conflicting files are moved into a timestamped
# backup directory; nothing is deleted during the install.
#
# Programs come from flake.nix through Nix, which is installed when missing.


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
DOTFILES_REPO="https://github.com/saravenpi/dotfiles"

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
    if ! command_exists curl && ! command_exists wget; then
        missing_deps="$missing_deps curl-or-wget"
    fi

    if [ -n "$missing_deps" ]; then
        error "Missing required dependencies:${missing_deps}"
        printf '\n%bPlease install the missing dependencies first:%b\n' "${YELLOW}" "${NC}"
        printf '%bSee installation instructions at: https://github.com/saravenpi/dotfiles#requirements%b\n' "${WHITE}" "${NC}"
        exit 1
    fi

    success "All dependencies are installed"
}

# Work out where the dotfiles live.
#
# A real checkout at ~/.dotfiles is the source of truth: it is used and updated
# in place, and it is never replaced by a symlink. An earlier installer did
# exactly that, moving the user's clone aside and leaving ~/.dotfiles a link.
# $DOTFILES, when set (tiroir exports it), overrides that location.
resolve_source() {
    script_dir="$(cd -- "$(dirname -- "$0")" && pwd -P)"

    # 1. $DOTFILES from the environment, when it points at a checkout.
    if [ -n "${DOTFILES:-}" ]; then
        if [ -f "$DOTFILES/install.sh" ] && [ -d "$DOTFILES/scripts" ]; then
            SOURCE_DIR="$(cd -P "$DOTFILES" 2>/dev/null && pwd -P)"
            info "Using \$DOTFILES checkout: $SOURCE_DIR"
            update_repo
            return 0
        fi
        warn "\$DOTFILES ($DOTFILES) is not a dotfiles checkout; ignoring it"
    fi

    # 2. A real checkout at ~/.dotfiles - the canonical location.
    if [ -d "$DOTFILES_LINK/.git" ] && [ ! -L "$DOTFILES_LINK" ]; then
        SOURCE_DIR="$DOTFILES_LINK"
        info "Using checkout: $SOURCE_DIR"
        update_repo
        return 0
    fi

    # 3. ~/.dotfiles is a symlink to a checkout (made by an older installer).
    #    Keep working from it, but never create one again.
    if [ -L "$DOTFILES_LINK" ]; then
        # readlink -f is missing before macOS 12.3 and on BusyBox, so resolve
        # through cd/pwd -P instead.
        resolved="$(cd -P "$DOTFILES_LINK" 2>/dev/null && pwd -P || true)"
        if [ -n "$resolved" ] && [ -d "$resolved" ]; then
            SOURCE_DIR="$resolved"
            warn "$DOTFILES_LINK is a symlink to $SOURCE_DIR; a real clone is preferred"
            return 0
        fi
        warn "Removing dangling symlink: $DOTFILES_LINK"
        rm -- "$DOTFILES_LINK"
    fi

    # 4. Running from a local checkout never clones over it.
    if [ -f "$script_dir/install.sh" ] && [ -d "$script_dir/scripts" ]; then
        SOURCE_DIR="$script_dir"
        info "Using local checkout: $SOURCE_DIR"
        return 0
    fi

    # 5. Something else lives at ~/.dotfiles - preserve it, then clone.
    if [ -e "$DOTFILES_LINK" ]; then
        mkdir -p -- "$BACKUP_DIR"
        mv -- "$DOTFILES_LINK" "$BACKUP_DIR/.dotfiles-pre-existing"
        warn "Existing $DOTFILES_LINK moved to $BACKUP_DIR/.dotfiles-pre-existing"
    fi

    info "Cloning dotfiles into $DOTFILES_LINK"
    if git clone --depth 1 "$DOTFILES_REPO" "$DOTFILES_LINK"; then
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

# Copy one existing item into the backup directory. Symlinks are skipped: they
# are recreated by tido and the link itself carries no data.
backup_item() {
    src="$1"
    dest="$2"
    label="$3"

    [ -e "$src" ] || return 1
    [ -L "$src" ] && return 1

    mkdir -p -- "$(dirname -- "$dest")"

    if cp -R -- "$src" "$dest" 2>/dev/null; then
        info "Backed up: $label"
        return 0
    fi

    warn "Failed to backup: $label"
    return 1
}

# Create backup of existing configuration
create_backup() {
    info "Creating backup of existing configuration..."
    mkdir -p -- "$BACKUP_DIR/.config"

    files_to_backup="
        .bashrc .bash_profile .bash_settings .bash_interactive
        .prompt .profile .zprofile .zshrc .zsh_interactive
        .zsh_settings .aliases .functions .variables
    "
    dirs_to_backup=".vim .fonts scripts .local/share/fonts"
    config_dirs_to_backup="nvim mise kitty sway hypr foot mako facile palette widgets vis yazi"

    backup_count=0

    for item in $files_to_backup; do
        if backup_item "$HOME/$item" "$BACKUP_DIR/$item" "$item"; then
            backup_count=$((backup_count + 1))
        fi
    done

    for item in $dirs_to_backup; do
        if backup_item "$HOME/$item" "$BACKUP_DIR/$item" "$item"; then
            backup_count=$((backup_count + 1))
        fi
    done

    for item in $config_dirs_to_backup; do
        if backup_item "$HOME/.config/$item" "$BACKUP_DIR/.config/$item" ".config/$item"; then
            backup_count=$((backup_count + 1))
        fi
    done

    if [ "$backup_count" -gt 0 ]; then
        success "Backed up $backup_count items to: $BACKUP_DIR"
    else
        info "No existing configuration files found to backup"
    fi
}

# Link every dotfiles package into $HOME with tido.
#
# tido is the single linker: it links all non-hidden package directories, so
# the installer does not pass a hardcoded list that can drift from the repo.
install_dotfiles() {
    tido_script="$SOURCE_DIR/scripts/scripts/tido"

    if [ ! -f "$tido_script" ]; then
        error "tido not found in $SOURCE_DIR"
        return 1
    fi

    info "Linking dotfiles with tido..."
    if sh -- "$tido_script" link --target "$HOME" --backup "$BACKUP_DIR"; then
        success "Dotfiles configuration completed"
    else
        error "Dotfiles linking failed"
        return 1
    fi
}

# macOS does not scan ~/.local/share/fonts the way fontconfig does on Linux, so
# the fonts package would be linked but never picked up. Symlink each font into
# ~/Library/Fonts, which Font Book and terminal emulators do read. Existing
# files are left alone; nothing is overwritten.
install_fonts_macos() {
    [ "$(uname -s)" = "Darwin" ] || return 0

    font_src="$HOME/.local/share/fonts"
    [ -d "$font_src" ] || return 0

    mkdir -p "$HOME/Library/Fonts"
    linked=0
    for font in "$font_src"/*.otf "$font_src"/*.ttf; do
        [ -e "$font" ] || continue
        dest="$HOME/Library/Fonts/${font##*/}"
        if [ -e "$dest" ] || [ -L "$dest" ]; then
            continue
        fi
        ln -s "$font" "$dest"
        linked=$((linked + 1))
    done

    if [ "$linked" -gt 0 ]; then
        success "Linked $linked font(s) into ~/Library/Fonts"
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
        warn "Termux cannot run Nix: install the Nix-on-Droid app and run this installer inside it"
        return 1
    fi

    for util in curl tar xz; do
        if ! command_exists "$util"; then
            warn "The Nix installer needs $util; install it, then re-run the installer"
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
        warn "Could not download the Nix installer"
        return 1
    fi

    info "Installing Nix ($mode)..."
    if sh "$nix_installer" "$mode" --yes --no-channel-add; then
        rm -f -- "$nix_installer"
        success "Installed Nix"
    else
        rm -f -- "$nix_installer"
        warn "Failed to install Nix"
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

# Install the packages declared in flake.nix. Nix-on-Droid and Macs with their
# own nix-darwin configuration switch the whole system; every other machine
# gets the standalone home-manager configuration for its platform. The
# nix-darwin and home-manager CLIs come from the flake's lock, so they always
# match the modules.
apply_nix() {
    nix="$(nix_bin)"
    [ -n "$nix" ] || return 0

    if command_exists nix-on-droid; then
        info "Switching the Nix-on-Droid configuration..."
        if nix-on-droid switch --flake "$SOURCE_DIR"; then
            success "Nix-on-Droid configuration applied"
        else
            warn "Nix-on-Droid switch failed"
        fi
        return 0
    fi

    if [ "$(uname -s)" = "Darwin" ]; then
        host="$(scutil --get LocalHostName 2>/dev/null || hostname -s)"
        if ! darwin_hosts="$("$nix" eval --json "$SOURCE_DIR#darwinConfigurations" --apply builtins.attrNames)"; then
            warn "flake.nix does not evaluate, skipping the packages"
            return 0
        fi
        if printf '%s\n' "$darwin_hosts" | grep -q "\"$host\""; then
            info "Switching the nix-darwin configuration for $host (asks for sudo)..."
            if sudo "$nix" run --inputs-from "$SOURCE_DIR" nix-darwin -- switch --flake "$SOURCE_DIR#$host"; then
                success "nix-darwin configuration applied"
            else
                warn "nix-darwin switch failed"
            fi
            return 0
        fi
    fi

    if ! system="$("$nix" eval --impure --raw --expr builtins.currentSystem)"; then
        warn "nix is not working, skipping the packages"
        return 0
    fi
    info "Applying the home-manager configuration for $system..."
    if "$nix" run --inputs-from "$SOURCE_DIR" home-manager -- \
        switch --flake "$SOURCE_DIR#$system" --impure -b hm-backup; then
        success "home-manager configuration applied"
    else
        warn "home-manager switch failed; flake.nix may not support $system"
    fi
}

facile_bin() {
    tool_bin facile
}

install_facile() {
    facile="$(facile_bin)"

    if [ -z "$facile" ]; then
        if ! command_exists curl && ! command_exists wget; then
            warn "neither curl nor wget available, skipping facile install"
            return 0
        fi

        mkdir -p -- "$HOME/.local/bin"
        info "Installing facile..."
        ok=0
        if command_exists curl; then
            curl -fsSL https://raw.githubusercontent.com/FacileStudio/facile/main/install.sh | bash >/dev/null 2>&1 && ok=1
        elif command_exists wget; then
            wget -qO- https://raw.githubusercontent.com/FacileStudio/facile/main/install.sh | bash >/dev/null 2>&1 && ok=1
        fi

        if [ "$ok" -eq 1 ]; then
            export PATH="$HOME/.local/bin:$PATH"
            facile="$(facile_bin)"
            success "Installed facile into $HOME/.local/bin"
        else
            warn "Failed to install facile"
            return 0
        fi
    else
        info "facile is already installed"
    fi

    if [ -n "$facile" ]; then
        missing_tools=""
        [ -n "$(tool_bin tiroir)" ] || missing_tools="$missing_tools tiroir"
        [ -n "$(tool_bin palette)" ] || missing_tools="$missing_tools palette"
        [ -n "$(tool_bin poke)" ] || missing_tools="$missing_tools poke"
        if [ -z "$missing_tools" ]; then
            info "facile tools already installed (tiroir, palette, poke)"
        else
            info "Installing facile tools:$missing_tools"
            # shellcheck disable=SC2086
            if "$facile" install $missing_tools; then
                success "Installed facile tools:$missing_tools"
            else
                warn "Some facile tools could not be installed"
            fi
        fi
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
    seed_tiroir_default "$tiroir_bin" BRAIN "$HOME/Documents/NuagePersonal/Wiki"
    seed_tiroir_default "$tiroir_bin" NUAGE "$HOME/Documents/NuagePersonal"
    seed_tiroir_default "$tiroir_bin" PORTALS "$HOME/Portals"
    seed_tiroir_default "$tiroir_bin" HARNESS "bulle"
    seed_tiroir_default "$tiroir_bin" EDITOR "vis"
    seed_tiroir_default "$tiroir_bin" MYBINS "$HOME/mybins"
    seed_tiroir_default "$tiroir_bin" XDG_CONFIG_HOME "${XDG_CONFIG_HOME:-$HOME/.config}"

    if [ "$tiroir_seeded" -gt 0 ]; then
        success "Seeded $tiroir_seeded tiroir default(s)"
    else
        info "tiroir already holds every default"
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
    printf '  %b-%b Backup:      %s\n' "${CYAN}" "${NC}" "$BACKUP_DIR"
    printf '  %b-%b Install time: %s\n' "${CYAN}" "${NC}" "$(date)"

    printf '\n%bManaging the symlinks:%b\n' "${WHITE}" "${NC}"
    printf '  %b-%b Re-link everything:  %btido link%b\n' "${CYAN}" "${NC}" "${YELLOW}" "${NC}"
    printf '  %b-%b Preview changes:     %btido list%b\n' "${CYAN}" "${NC}" "${YELLOW}" "${NC}"
    printf '  %b-%b Remove a package:    %btido unlink nvim%b\n' "${CYAN}" "${NC}" "${YELLOW}" "${NC}"
    printf '  %b-%b Clean backup files:  %btido clean%b\n' "${CYAN}" "${NC}" "${YELLOW}" "${NC}"

    printf '\n%bNext Steps:%b\n' "${WHITE}" "${NC}"
    printf '  %b1.%b Restart your terminal or run: %bsource ~/.bashrc%b (or ~/.zshrc)\n' "${CYAN}" "${NC}" "${YELLOW}" "${NC}"
    printf '  %b2.%b Install optional GUI apps as needed\n' "${CYAN}" "${NC}"
    printf '  %b3.%b See README for program installation links\n' "${CYAN}" "${NC}"

    warn_login_shell

    printf '\n%bReport issues at:%b\n' "${WHITE}" "${NC}"
    printf '  %bhttps://github.com/saravenpi/dotfiles/issues%b\n' "${BLUE}" "${NC}"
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

    if [ -f /etc/alpine-release ] || (command_exists ldd && ldd --version 2>&1 | grep -qi musl); then
        if [ ! -f /usr/include/linux/errqueue.h ] || ! command_exists cc; then
            warn "musl detected without build essentials; for Node and C/Rust tools, install: apk add build-base linux-headers libgcc libstdc++"
        fi
    fi

    resolve_source
    init_submodules

    printf '\n%bInstalling dotfiles...%b\n' "${YELLOW}" "${NC}"
    printf '%bBackup location: %s%b\n' "${WHITE}" "$BACKUP_DIR" "${NC}"

    create_backup
    install_dotfiles || { error "Dotfiles installation failed"; exit 1; }
    install_fonts_macos
    if install_nix; then
        enable_flakes
        apply_nix
    fi
    install_facile
    seed_tiroir_defaults

    show_summary

    success "Installation completed successfully!"
}

main "$@"
