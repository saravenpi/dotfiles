# dotfiles

Personal dotfiles for macOS, Linux and Android. kit installs the packages, and home-manager links every config file into `$HOME`.

## Requirements

Core dependencies:

- `git`
- `curl` (for the one-line install)

### macOS

The installer needs only `git` and `curl`; run `xcode-select --install` first if
`git` is missing. Homebrew is picked up automatically from `/opt/homebrew` or
`/usr/local` when it is installed. Packages come from Nix; see [Nix](#nix).

The Linux desktop packages (`sway`, `hypr`, `foot`, `mako`, `niri`, `waybar`,
`widgets`) have no macOS equivalent and are left unused; `kitty` is the terminal.
Fonts are linked into `~/Library/Fonts` because macOS does not read
`~/.local/share/fonts`, and `setwallpaper` uses `osascript` instead of the
Wayland/X11 tools. The Linux-only session setup in the shell profiles (Sway on
tty1, XDG runtime directories, wlroots variables) is skipped automatically.

### Environment and edge cases

- Seat management: start Sway directly with `exec sway` from your login shell on tty1 (the shell profiles do this for you). Do not wrap it in `seatd-launch` or `dbus-run-session`; wrapping drops terminal session leadership and breaks DRM master acquisition in `libseat`. To use Hyprland instead, change the `exec` line in `~/.profile`, `~/.zprofile` and `~/.bash_profile` to `exec Hyprland`.
- Virtual machines: virtual DRM drivers (such as UTM or QEMU using `virtio-gpu`, VirtualBox, or VMware) lack hardware cursor planes and often fail to provide 3D hardware contexts. Shell profiles auto-detect virtual GPU devices and set `WLR_RENDERER=pixman` (switching the compositor to fast 2D CPU rendering to eliminate lag and buffer flickers), `WLR_NO_HARDWARE_CURSORS=1`, `WLR_SCENE_DISABLE_DIRECT_SCANOUT=1`, and `WLR_DRM_NO_MODIFIERS=1`. The sway output settings disable adaptive sync and set `max_render_time off`.
- Runtime directory: on distributions without systemd (Alpine with OpenRC, Void with runit), shell profiles fall back to creating `/tmp/user-$(id -u)` with mode `0700` if `XDG_RUNTIME_DIR` is not set.
- Clipboard: `tmux-yank` needs a clipboard helper — `wl-clipboard` on Wayland, or `xclip`/`xsel` on X11. `pbcopy` is used on macOS.

The prompt is a small custom script shared by both shells: `shell/.prompt` is
linked to `~/.prompt` and sourced by `~/.zshrc` and `~/.bashrc` alike, so bash
and zsh show the same prompt.

## Environment Variables

The aliases, functions and a few scripts are driven by environment variables.
The recommended place to set them is the tiroir store: `~/.variables` runs
`tiroir export`, so every interactive shell gets them without putting machine
paths in the repository. Set only the ones your workflow uses; an alias built
from an unset variable degrades to `cd` with no argument.

`~/.variables` also derives the Nuage paths, so one value per machine is enough:
`NUAGE` defaults to `~/Nuage`, `BRAIN` to `$NUAGE/Brain`, `WALLPAPERS` to
`$NUAGE/Pictures/Wallpapers` and `PORTALS` to `$NUAGE/Portals`. A value in the
tiroir store always wins. Notes, portals and wallpapers therefore live in one
synced space and every machine finds them the same way. On a new machine: run the
installer, then `nuage login` and `nuage sync`, then open a new shell. The
installer installs `nuage` through kit and, when its config lists no space yet,
points the personal space at `$NUAGE`.

The installer seeds the missing keys through `tiroir` with the defaults this
configuration expects: `DOTFILES` (the checkout it links), `WORKSPACE=~/Code`,
`WORKSPACE_PRO=~/Code/Facile`, `NUAGE=~/Nuage`, `HARNESS=bulle`,
`EDITOR=nvim`, `MYBINS=~/mybins` and `XDG_CONFIG_HOME=~/.config`. Existing
values are never overwritten. `SCHOOL` and `NTFY_SH` have no default because
only you can choose a school directory or an ntfy topic.

| Variable        | Used by | Purpose |
| --------------- | ------- | ------- |
| `DOTFILES`      | `god` | Path to this checkout, always `~/.dotfiles`. Tiroir exports it. |
| `WORKSPACE`     | `goc` | Main workspace directory. |
| `WORKSPACE_PRO` | `gow` | Work/professional workspace directory. |
| `SCHOOL`        | `gos` | School directory. |
| `NUAGE`         | `gon`, `setwallpaper` | Local directory of your personal Nuage space. The one path to set per machine. |
| `BRAIN`         | `gob`, `brain`, `b`, `bnn`, `j`, `journal_check` | Notes vault, `$NUAGE/Brain` unless set. `j` writes to `$BRAIN/Journal` and reads `$BRAIN/Templates/daily_template.md`. `journal_check` reads `$BRAIN/Journal` to warn at shell startup when today's note is missing. |
| `WALLPAPERS`    | `setwallpaper` | Wallpaper folder, `$NUAGE/Pictures/Wallpapers` unless set. |
| `PORTALS`       | `cportal` | Directory holding portal YAML files, `$NUAGE/Portals` unless set. |
| `HARNESS`       | `a` (when `bulle` is installed) | Command the `a` alias runs. |
| `NTFY_SH`       | `tellme` | ntfy.sh topic URL used for notifications. |
| `EDITOR`        | `e` and the `c*`/`brain` aliases, `j` | Editor command. Defaults to `nvim`; override it in tiroir or the environment. |
| `MYBINS`        | `~/.bash_settings`, `~/.zsh_settings` | Local binary directory added to `PATH`; defaults to `~/mybins`. |
| `XDG_CONFIG_HOME` | `setwallpaper` | Config root; defaults to `~/.config`. |
| `EZA_CONFIG_DIR` | `eza` | Directory holding the eza `theme.yml`, `~/.config/eza` unless set. macOS otherwise reads `~/Library/Application Support/eza`. |
| `WLR_RENDERER`  | sway on Linux | Optional renderer override (`pixman` on VMs); detected automatically when a virtual GPU is present. |

`ANDROID_HOME` is discovered from the usual SDK locations. `DISPLAY`,
`WAYLAND_DISPLAY`, `SWAYSOCK`, `NIRI_SOCKET`, `HYPRLAND_INSTANCE_SIGNATURE`,
`XDG_CURRENT_DESKTOP`, `TMUX` and `TMUX_PANE` come from the running session:
`setwallpaper` and the shell helpers use them to pick a backend, and none of
them need to be set by hand. `XDG_RUNTIME_DIR` is created on Linux when missing.

## Install

```sh
curl -fsSL https://forge.facile.studio/yann/dotfiles/raw/branch/main/install.sh | sh
```

The installer installs Nix when it is missing, then the packages.

Run from a checkout (`./install.sh`) and that checkout is used as-is; the
installer never clones over a local checkout.

The checkout must live at `~/.dotfiles`, because every link points there. The
installer clones it when missing and fast-forwards it with `git pull` when
present. Run from a checkout anywhere else, it stops and asks you to move it.

### Manual install

```sh
git clone https://forge.facile.studio/yann/dotfiles ~/.dotfiles
~/.dotfiles/install.sh
```

## What The Installer Does

1. Uses the clone at `~/.dotfiles`, or clones it, and fast-forwards it
2. Initializes git submodules (the zsh-autosuggestions plugin lives in one)
3. Installs Nix when it is missing and enables flakes in
   `~/.config/nix/nix.conf`
4. Switches the configuration for this machine (see [Nix](#nix)): it links
   every config file into `$HOME`, and installs the platform-only packages
   home-manager keeps (`mas` on macOS). A file in the way is renamed with an
   `.hm-backup` suffix, never deleted
5. Installs [kit](https://forge.facile.studio/FacileStudio/kit) when it is missing,
   runs `kit sync` to install the tracked package list, and adds `tiroir` and
   `nuage` when they are missing
6. Seeds the missing environment defaults in `tiroir` (see above), leaving
   every value already in the store untouched
7. Warns if the `tmux-yank` clipboard helper is missing (it is not installed
   for you)

## Nix

The package list lives in `kit/.config/kit/kit.yml`, and kit installs it from
that file. `nix/home.nix` only holds packages that kit cannot express per
platform (`mas` on macOS; Android gets its tools from `nix/droid.nix`).
`nix/links.nix` links the config files: every top-level directory of the
repository is a package whose contents mirror `$HOME`, so adding a package
needs no list to update. The `nix` directory is the exception: it holds this
configuration and is never linked. `~/.config/kit` is linked as a directory,
so kit writes the tracked `kit.yml` through the link instead of replacing a
file symlink. Each link points straight at the file in `~/.dotfiles`, not at a
copy in the Nix store, so editing a config takes effect at once. Adding or
removing a file needs a switch: re-run `~/.dotfiles/install.sh`. The flake exposes
one configuration per platform, and the installer picks the right one:

| Machine | Configuration | Applied with |
| --- | --- | --- |
| lucy (macOS) | `darwinConfigurations.lucy` | `sudo darwin-rebuild switch --flake ~/.dotfiles#lucy` |
| Any other Mac, Linux | `homeConfigurations.<system>` | `home-manager switch --flake ~/.dotfiles#<system> --impure` |
| Android | `nixOnDroidConfigurations.default` | `nix-on-droid switch --flake ~/.dotfiles` |

`<system>` is `aarch64-darwin`, `x86_64-linux` or `aarch64-linux`. The
home-manager configurations read `$USER` and `$HOME`, hence `--impure`, so one
flake fits every username. Intel Macs are out: nixpkgs 26.11 dropped
`x86_64-darwin`.

How Nix gets installed:

- **macOS, Debian and other systemd distros:** multi-user install with the
  daemon. Needs `sudo`.
- **Alpine, containers, anything without systemd:** single-user install.
  Needs `curl`, `tar` and `xz`: `apk add curl tar xz`.
- **Android:** plain Termux cannot run Nix. Install the
  [Nix-on-Droid](https://github.com/nix-community/nix-on-droid) app, clone
  the repo inside it, and run `./install.sh`. aarch64 only.

To set `zsh` from Nix as the login shell on Linux, add it to `/etc/shells`
first: `command -v zsh | sudo tee -a /etc/shells`, then `chsh -s "$(command -v zsh)"`.

## Packages

| Package   | Installs                                      |
| --------- | --------------------------------------------- |
| `bash`    | `~/.bashrc`, `~/.bash_profile`, `~/.bash_*`   |
| `shell`   | `~/.aliases`, `~/.functions`, `~/.variables`, `~/.prompt` |
| `nvim`    | `~/.config/nvim` (default editor)             |
| `vim`     | `~/.vim`                                      |
| `tmux`    | `~/.config/tmux/tmux.conf`, `~/.config/tmux/plugins` |
| `fonts`   | `~/.local/share/fonts` (Helvetica, undefined Nerd Font), linked into `~/Library/Fonts` on macOS |
| `icons`   | `~/.config/icons` (`icons.json` holds your file, extension and folder icons for nvim and eza; `base.json` snapshots the `mini.icons` built-ins) |
| `eza`     | `~/.config/eza/theme.yml` (generated by `eza-theme`)   |
| `scripts` | `~/.local/bin` (includes `setwallpaper`, `eza-theme` and `icons-base`, added to `PATH`) |
| `kit`     | `~/.config/kit` (linked to the tracked `kit/.config/kit/kit.yml` package list; kit writes it directly) |
| `bulle`   | `~/.config/bulle/config.yml` (the server owns the provider, models, persona, Matrix bot and jobs; your personal prompt lives in tiroir as `BULLE_ADDITIONAL_PROMPT`, never in the repo) |
| `sway`    | `~/.config/sway` (the alternative session)    |
| `hypr`    | `~/.config/hypr` (Hyprland, the default session) |
| `foot`    | `~/.config/foot`                              |
| `kitty`   | `~/.config/kitty` (kitty.conf + palette colors) |
| `ghostty` | `~/.config/ghostty` (config + `themes/palette`, Undefined Nerd Font Mono) |
| `mako`    | `~/.config/mako` (config + palette colors)    |
| `yazi`    | `~/.config/yazi` (palette-generated theme)    |
| `qutebrowser` | `~/.config/qutebrowser` (config.py + palette-generated `palette.py`; linked to `~/.qutebrowser` too on macOS) |

On macOS the Linux-only desktop packages (`foot`, `hypr`, `mako`, `niri`,
`sway`, `waybar`, `widgets`) are not linked. A directory that several packages
write into, such as `~/.config`, stays a real directory with one link per
package inside it.

`palette sync` writes Yazi's theme to `~/.config/yazi/theme.toml`, which the
`yazi` package versions. Yazi merges it over its built-in dark/light preset,
so only the colors are managed here; layout, icons and keymaps stay in
`yazi.toml` and `keymap.toml`. Yazi reads the theme at startup, so restart it
after a palette change (requires `palette` 0.12.0 or newer).

`palette sync` writes qutebrowser's colors to `~/.qutebrowser/palette.py` on
macOS and `~/.config/qutebrowser/palette.py` on Linux. The hand-written
`config.py` pulls that fragment in with `config.source("palette.py")`, so
keybinds, fonts and dark-mode policy stay in the repository file and only the
colors are generated. Qutebrowser has no reload signal: run `:config-source` in
a running instance, or restart it, after a palette change.

`config.py` also points the startup page and every new tab at
`$PORTALS/personal.index.html`, the page generated from `personal.portal.yml` in
the Nuage portals repository. `PORTALS` comes from the environment and falls back
to `~/Nuage/Portals`, so launching from a shell or from the macOS app bundle
reaches the same file.

The qutebrowser package needs `palette` 0.13.0 or newer for the `palette.py`
fragment; until that release is installed, `palette sync` writes no fragment and
qutebrowser reports that `palette.py` is missing.

The `fonts` package also ships a **Helvetica** family
(`texgyreheros-{regular,bold,italic,bolditalic}.otf`, next to
`fonts/LICENSE-TeXGyreHeros.txt`). Helvetica is a commercial Monotype typeface,
so those files are [TeX Gyre Heros](https://mirrors.ctan.org/fonts/tex-gyre.zip)
v2.004 from CTAN — a metrically identical revival — with only their internal
name table rewritten so the family reads `Helvetica`. A Typst document written
with `#text(font: "Helvetica")` therefore compiles with real Helvetica metrics
without a single line changed, and any other fontconfig program finds the same
family under the same name. The copyright strings inside the OTFs and the GUST
Font License are untouched.

The `fonts` package ships `UndefinedNerdFontMono-Medium.otf`, the `undefined`
monospace face patched with the Nerd Fonts v3.5.1 glyph set (single-width, family
`Undefined Nerd Font Mono`). `foot`, `ghostty`, `kitty` and the sway title font all
use it.

Desktop widgets (statusbar, sidebar, launcher) live in the separate
[yann/widgets](https://forge.facile.studio/yann/widgets) Cargo workspace;
`make install` puts their binaries in `~/.local/bin`, which the Hyprland and
sway configs start. `palette sync` writes the shared colors to
`~/.config/widgets/palette.css`; the widgets watch that file and restyle
themselves the moment it changes, so no restart is needed. Each widget also
reads its own stylesheet from `~/.config/widgets/<name>.css` (for example
`~/.config/widgets/statusbar.css`) when that file exists, and watches it for
changes — copy any widget's `style.css` there, edit it, and the widget
restyles in place. When the file is absent the widget falls back to its
compiled-in default. Sway re-applies the palette on every reload
(`exec_always palette sync --no-reload`), so `mod+Shift+r` also refreshes
the widgets there; the Hyprland config runs `palette sync --no-reload` once
at login.

## Notifications

Two programs here can serve Wayland notifications, and only one can run at a
time: a session bus has exactly one owner of `org.freedesktop.Notifications`.

- The **sidebar** from [yann/widgets](https://forge.facile.studio/yann/widgets)
  is the default. It owns the bus name from login, keeps the last 50
  notifications in `$XDG_STATE_HOME/widgets/notifications.json`, shows them in
  the top-right as they arrive and lists the history under `mod+n`. Hyprland
  starts it from `~/.config/hypr/hyprland.conf` and sway from
  `~/.config/sway/config`; `mako` must not run alongside it.
- **mako** is the alternative. Its config is packaged here (`~/.config/mako`):
  `config` sets the size, spacing and behaviour, and `palette.conf` carries the
  colors, generated by `palette sync` and pulled in with `include=`. To use mako
  instead, start `mako` and drop the `sidebar` line from the Hyprland or sway
  config.

`palette sync` reloads a running mako with `makoctl reload`, so either choice
stays on the same colors as the rest of the desktop.

## Wallpaper

The images are not in this repository. They live in `$WALLPAPERS` (by default
`$NUAGE/Pictures/Wallpapers`, see Environment Variables), so any machine that
syncs Nuage has the same set. A fresh install themes from the tracked `palette`
config and needs no image; run `nuage sync` before the first `setwallpaper`.

`setwallpaper <image>` accepts a path or a bare file name from that folder,
records the image in `~/.config/wallpaper` and applies it
to the running session. On sway it also regenerates
`~/.config/sway/wallpaper.conf` (`output * bg <image> fill`, included by the
sway config); on Hyprland it writes `~/.config/hypr/wallpaper.conf`
(`exec-once = swaybg …`, included by the Hyprland config), so the same image
comes back after a reload or a restart; a niri config gets the equivalent
`~/.config/niri/wallpaper.kdl` once `include "wallpaper.kdl"` is added to it by
hand. Other Wayland compositors use
a `swaybg` daemon, X11 uses the first of `feh`, `xwallpaper`, `nitrogen` and
`hsetroot` that is installed, GNOME/KDE/XFCE use their own tools, and macOS uses
`osascript` (`-a`/`--all-spaces` sets every Space).

Once the image is applied, `setwallpaper` runs `palette generate <image> -s`:
it regenerates `~/.config/palette/config.yml` from the new wallpaper and syncs
every target (Kitty, tmux, Neovim, sway, Hyprland, foot, waybar, widgets, mako,
Yazi and Vim). A missing or failing `palette` only prints a warning; the
wallpaper change itself still succeeds.

## Icons

`icons/.config/icons/icons.json` is the file to edit. It lists icons for file
names, extensions and folder names, each with a glyph and a color name, plus the
table that maps each color name to a palette color.

Neovim reads it at startup and gives it to `mini.icons`. eza reads
`~/.config/eza/theme.yml`, which `scripts/eza-theme` generates from
`icons.json` and `base.json`. After you edit `icons.json`, run `eza-theme`; CI
fails when the committed theme is stale. Both tools take their colors from the
palette, so `palette sync` recolors them.

`base.json` is a snapshot of the icons `mini.icons` ships (its file names, folder
names and extensions) plus the names and extensions that Neovim's filetype
detection knows, such as `Dockerfile`, `justfile` and `.gitmodules`. It lets eza
show the same icon as nvim for names you did not override. Your entries in
`icons.json` win over it. Run `icons-base` after a `mini.icons` or Neovim
update; it needs `nvim` and the plugin checkout (`MINI_ICONS` overrides the
default `~/.local/share/nvim/lazy/mini.icons`).

Neo-tree takes file icons from `mini.icons` and, through the icon provider in
`plugins/core.lua`, folder icons from the `directories` section. A folder
without an entry keeps neo-tree's own folder glyph, and a named folder keeps
its glyph whether it is open or closed.

Rules to know:

- Names match exactly and case-sensitively, in both tools. There are no globs, so
  each `.env.*` variant needs its own entry.
- eza has one name table for files and folders. When a name is both, the folder
  wins (today only `.git`).
- eza shows theme icons only when color output is on (`--color=never` falls back
  to its own icons).
- A name listed in neither file keeps eza's own icon.
- Names that Neovim detects with a rule function or a pattern, such as
  `Makefile`, `go.mod` and `.vimrc`, cannot be listed automatically. `icons-base`
  carries a short seed list (`pattern_names`) for the common ones; add a name
  there when eza and nvim disagree on it.

## Submodules

`zsh/.zsh/zsh-autosuggestions` is a git submodule pinned to a specific commit.
The installer initializes it.

## Continuous Integration

`.github/workflows/nix.yml` runs on Linux and macOS. It lints `install.sh` and
the icon scripts, checks that `eza-theme` output is up to date, activates `nix/links.nix` alone in a scratch `HOME` with a pre-existing
`.bashrc`, and asserts the links, the `.hm-backup` copy and the Linux-only
packages. It then evaluates every configuration in the flake. The link test
skips the packages, so it does not download any toolchain.

## Backups And Recovery

Nothing is deleted while installing. When home-manager would replace a file
that it does not manage, it renames that file with an `.hm-backup` suffix in
place. To recover one, delete the link and rename the backup back. A previous
switch is one command away: `darwin-rebuild --rollback` on lucy,
`home-manager generations` elsewhere.
