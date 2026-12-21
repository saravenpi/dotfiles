# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project
adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.34.1] - 2026-12-21

### Changed

- `ghostty`: use `Undefined Nerd Font` (`Medium`) instead of `Undefined Nerd Font Mono`.
- `icons`, `tmux`: switch `prompt.shell` glyph to `󰞷` and tighten window tab spacing between `@pane_icons` and the window title to 1 space.

### Fixed

- `tmux`: prefix `<` and `>` now use `#{window_start_flag}`/`#{window_end_flag}` instead of lexicographic index comparisons (fixing `>` at 10+ windows), rotate cleanly across the first and last positions, and also bind `C-S-<`/`C-S->` for overlapping Ctrl under Ghostty `extkeys`.

## [0.34.0] - 2026-12-20

### Added

- `tmux`: pill-shaped status bar containers (``/``) across `status-left`, window tabs, `git-status.sh`, `facile-pulse.sh`, and the `status-right` mode indicator, with a neutral `#333333` active/session pill and state-driven mode colors.
- `tmux`: enabled `automatic-rename` formatted to the pane's current directory basename (`#{b:pane_current_path}`).

### Changed

- `tmux`: harmonized status bar spacing to 1 space between pills, zero outer edge padding, and 2 spaces between pane icons and the window title.

## [0.33.2] - 2026-12-19

### Changed

- `tmux`: removed `│` status bar separators and harmonized spacing to 3 spaces across `status-left`, window tabs, `git-status.sh`, and `facile-pulse.sh`.

## [0.33.1] - 2026-12-19

### Changed

- `tmux`: added `│` separators with extra padding after `status-left`, between tabs, and between right-side status segments (`git-status.sh`, `facile-pulse.sh`, and the mode indicator).
- `tmux`: `facile-pulse.sh` shows `󰗠 0 down` for `sonde` when no monitors are down instead of an icon alone.

## [0.33.0] - 2026-12-19

### Added

- `icons`: `icons.json` defines `prompt.editor` (``) and `prompt.shell` (``) glyphs.
- `tmux`: window tabs render one ordered icon per pane via `@pane_icons` (dynamic agent state, neutral editor, `ssh`, `nix` shell, or normal shell colored when a command is running), refreshed on pane lifecycle hooks and `status-interval 5`.
- `nix`: `flake.nix` provides a default `devShell` (`jq`, `shellcheck`, `yq-go`).

### Changed

- `tmux`: `status-left` uses the tmux icon (``) for the session name and `window-status-separator` renders `│` between tabs.

### Fixed

- `tmux`: `git-status.sh` passes `--no-optional-locks` to avoid `.git/index.lock` races during status refreshes.

## [0.32.1] - 2026-12-19

### Fixed

- `tmux`: [agent-status.sh](tmux/.config/tmux/scripts/agent-status.sh) matches pane IDs exactly with `awk` and re-syncs windows whose `@agent_icons` drifted from active state files.

## [0.32.0] - 2026-12-19

### Added

- `tmux`: [agent-status.sh](tmux/.config/tmux/scripts/agent-status.sh) tracks per-pane agent state (`working`, `waiting`, `done`, `idle`) and renders one colored icon per active agent pane in the window tab (`@agent_icons`) without altering the tab name color.
- `bulle`: wired `session_start`, `before_tool_call`, and `after_tool_call` hooks in `config.yml` to update tmux tab agent status.

### Removed

- `tmux`: removed the vendored `tmux-agent-sidebar` plugin and its `plugins.conf` entry.

## [0.31.0] - 2026-12-19

### Added

- `icons`: `icons.json` defines `prompt` glyphs (`branch`, `nix`, `ssh`) used by both the shell prompt and tmux.
- `tmux`: window tabs show the SSH icon (`@ssh_icon`) whenever any pane in the window is running `ssh`.
- `tmux`: `status-right` shows the active pane's git branch and dirty state (`git-status.sh`), a 60s background-cached Facile pulse (`facile-pulse.sh` for `sablier`, `sonde`, and `courrier`), and a colored mode indicator with icons (`PREFIX`, `COPY`, `SYNC`, `ZOOM`, `NORMAL`).
- `kit`: added `sonde` to `kit.yml`.

### Changed

- `shell`: `.prompt` reads `branch`, `nix`, and `ssh` glyphs from `~/.config/icons/icons.json` with `jq`, keeping the existing glyphs as fallbacks.
- `eza`: regenerated `theme.yml` from `icons.json` and `base.json`.

## [0.30.0] - 2026-12-17

### Changed

- `nix`: kit is now the single package manager. The remaining packages from
  `nix/home.nix` moved to `kit/.config/kit/kit.yml`; home-manager keeps only
  `mas` on macOS and links config files. Android keeps its tools in
  `nix/droid.nix`.
- `nix/links.nix`: `~/.config/kit` is linked as a directory, so kit writes the
  tracked `kit.yml` through the link instead of replacing a file symlink.
- `shell`: every shell profile puts kit's Nix profile on `PATH`, ahead of the
  home-manager and Homebrew paths.
- `kit`: the installer fallback no longer tries to add `palette` and `poke`,
  which are not in the kit catalog.
- `kit`: `poke` and `palette` are installed from their own Nix flakes.
- `qutebrowser`: the window is frameless, so macOS no longer draws a title bar
  over the browser.

### Removed

- `fusible` from `nix/home.nix`.
- `mise`: removed from `kit.yml`, from the shell profiles and aliases, and
  the `mise` package with `~/.config/mise`.

## [0.29.0] - 2026-12-13

### Added

- `shell`: the zsh welcome prints a reminder when today's journal entry is
  missing. `journal_check` looks for `$BRAIN/Journal/<date>.md` and names the
  last entry it finds, so a forgotten day is visible under the `poke spawn`
  banner instead of going unnoticed.

- `qutebrowser`: the browser config is tracked, with a hand-written `config.py`
  that takes its colors from `palette sync` through
  `config.source("palette.py")`. `links.nix` links each file a second time under
  `~/.qutebrowser` on macOS, where qutebrowser reads its config instead of the
  XDG directory, and the package directory is kept real so bookmarks and
  quickmarks stay out of the repository.

- `qutebrowser`: the startup page and every new tab open the personal portal
  built from `$PORTALS`, which defaults to `~/Nuage/Portals`. The path is read
  from the environment at config load, so the shell and the macOS app bundle
  land on the same page.

### Fixed

- `qutebrowser`: the config swallows the macOS file-open event for
  `.qutebrowser-wrapped`, the script the nix wrapper runs qutebrowser through.
  Qt reports the process arguments back as file-open events, so without this
  every launch opened a tab showing that script.

## [0.28.1] - 2026-12-12

### Fixed

- `nix`: the home-manager input is updated to a commit that reports the same Nixpkgs release (27.05), so `darwin-rebuild switch` no longer prints the Nixpkgs release mismatch warning.

## [0.28.0] - 2026-12-12

### Fixed

- `tmux`: `prefix <` and `prefix >` no longer wrap around. From the first window
  `<` moved that window to the end of the list, and from the last `>` moved it to
  the front; both are now no-ops at the edges. The guard compares
  `#{>:#{window_index},#{base-index}}` and `#{<:#{window_index},#{session_windows}}`,
  because an unbraced `#window_index` inside a comparison is not expanded and
  silently evaluates false.
- `sway`, `shell`, `setwallpaper`: wallpapers now live at
  `$NUAGE/Pictures/Wallpapers`. The derived `WALLPAPERS` value, the bare-name
  lookup in `setwallpaper` and the sway include all point there.

### Changed

- `shell`: `PORTALS` is derived as `$NUAGE/Portals` like the other Nuage paths,
  and the installer no longer seeds it, so a folder moved inside Nuage cannot
  leave a stale absolute path in tiroir.
- `sway`: the tracked default wallpaper is now
  `$NUAGE/Pictures/Wallpapers/daniel-sessler-AUPja_8Smd0-unsplash.jpg` instead of
  `celebi.jpeg`.

## [0.27.0] - 2026-12-12

### Added

- `icons`: `icons.json` gains icons for `trio.yml` and folder icons for `apps`, `cli`, `client` and `packages`.

### Changed

- `scripts`: moved from `~/scripts` to `~/.local/bin`, adhering to the XDG Base Directory specification. The `scripts` package links scripts individually into `~/.local/bin`, keeping non-managed executables intact, and drops the redundant `~/scripts` path from shell settings.

## [0.26.0] - 2026-12-10

### Added

- `tmux`: `prefix <` and `prefix >` swap the window with its left or right neighbour and keep focus on it. Both repeat, so you can keep moving without the prefix.
- `nvim`: the `svelte` language server, and treesitter parsers for `svelte`, `markdown`, `markdown_inline`, `go` and `rust`.
- `shell`: the prompt colours the nix glyph blue.

### Changed

- `fonts`: the proportional `UndefinedNerdFont-Medium.otf` and the plain `undefined-medium.otf` are removed. `UndefinedNerdFontMono-Medium.otf` is the only Undefined font shipped. `foot`, `ghostty`, `kitty` and sway use it.
- `nvim`: neo-tree uses libuv file watching. Plugin lock file updated.
- `nix`: `nixpkgs` lock updated.

## [0.25.0] - 2026-12-10

### Added

- `nvim`: neo-tree shows the folder icons from the `directories` section of `icons.json`. Files keep neo-tree's default icon provider, and a folder without an entry keeps neo-tree's own glyph.

### Changed

- `icons`: `base.json` now also holds the names and extensions that Neovim's filetype detection resolves (`Dockerfile`, `justfile`, `Gemfile`, `.gitmodules`, `.npmrc` and about 370 more), plus a seed list for names detected by rule or pattern (`Makefile`, `go.mod`, `build.gradle`, common dotfiles). Before, eza kept its own icon for 12 of 54 common project filenames. It grew from 68 file names and 135 extensions to 444 and 1,112.
- `eza`: `theme.yml` grows from 60 KB to 140 KB (575 names, 1,112 extensions). eza starts about 4 ms slower.
- `scripts`: `icons-base` reads Neovim's own filetype tables and stops with a clear error if a Neovim update moves them.

## [0.24.0] - 2026-12-10

### Added

- `icons`: `icons.json` gains icons for `lefthook`, `.goreleaser`, `.golangci`, `douane.yml`, `casier.yml`, `fusible.yml`, `bom.yml`, the `.env` family, `opencode.json`, `flake.lock`, `mise.lock`, `.mcp.json`, `vercel.json` and `bunfig.toml`, plus a new `directories` section (`cmd`, `scripts`, `internal`, `dist`, `assets`, `public`, `static`, `migrations`, `routes`, `components`, `api`, `fonts`, `styles`, `wallpapers`).
- `icons`: `base.json`, a snapshot of the `mini.icons` built-in file, folder and extension icons, written by the new `icons-base` script. `eza-theme` merges it under `icons.json`, so eza shows the same glyph and color as nvim for every name, not only the ones you overrode.
- `shell`: the prompt shows a branch glyph, a nix glyph and, in an SSH session, an SSH glyph before the host. On the Linux console (`TERM=linux`) it keeps the old `(branch)` and `[nix]` text.

### Changed

- `nvim`: `plugins/icons.lua` passes the `directories` section to `mini.icons`.
- `eza`: `theme.yml` now covers 204 names and 135 extensions instead of 31 names and 2 extensions. A name that is both a file and a folder (`.git`) shows the folder icon.

## [0.23.0] - 2026-12-10

### Added

- `icons` package: `~/.config/icons/icons.json` is the single source of the file and extension icons, with a color name per icon and one table that maps each color name to a palette color.
- `eza` package: `~/.config/eza/theme.yml`, generated from `icons.json` by the new `eza-theme` script (`eza-theme --check` fails when the file is stale, and CI runs it). eza shows the same glyphs as nvim and takes its colors from the terminal palette that `palette sync` writes.
- `shell`: `~/.variables` sets `EZA_CONFIG_DIR` to `~/.config/eza`, because eza on macOS otherwise reads `~/Library/Application Support/eza`.

### Changed

- `nvim`: `plugins/icons.lua` reads the icons from `icons.json` and defines the `MiniIcons*` highlight groups from the palette. Green, purple, orange and grey icons, and the LSP kind icons that use them, now use palette colors. Before, green was Neovim's built-in mint and purple resolved to the yellow of `Constant`.

## [0.22.0] - 2026-12-10

### Added

- `shell`: `~/.variables` derives `NUAGE` (default `~/Nuage`), `BRAIN` (`$NUAGE/Brain`) and `WALLPAPERS` (`$NUAGE/wallpapers`), so one tiroir value per machine drives the notes, the wallpapers and the aliases. A tiroir value still overrides each one.
- `install.sh`: installs `nuage` through kit, points the Nuage personal space at `$NUAGE` when its config lists no space, and prints `nuage login && nuage sync` as a next step.

### Changed

- `install.sh`: seeds `NUAGE=~/Nuage` and no longer seeds `BRAIN`, which is derived. The old defaults pointed at `~/Documents/NuagePersonal`, a folder `nuage` never creates.
- `setwallpaper`: a bare file name is looked up in `$WALLPAPERS`, then `$NUAGE/wallpapers`, then `~/Nuage/wallpapers`.
- `sway`: the default wallpaper points to `~/Nuage/wallpapers/celebi.jpeg`.

### Removed

- `wallpapers` package: the images now live only in the Nuage `wallpapers` folder. This also drops the `~/wallpapers` home-manager link.

## [0.21.0] - 2026-12-09

### Added

- `just`: installed by Nix in `nix/home.nix` as a default command runner.
- `switch`: one command that applies the Nix configuration on any OS (nix-darwin, home-manager or nix-on-droid).
- `nd`: alias for `nix develop`.
- `tmux`: `prefix \` splits the window horizontally.
- `shell`: when `eza` is installed, `ls` and its aliases (`ll`, `la`, `lal`, `lla`, `l`) use it with icons and directories first, and `tn` prints an `eza` tree with icons.
- `ghostty` package: `~/.config/ghostty/config` and `themes/palette`, so Ghostty uses Undefined Nerd Font Mono and the palette colors. `palette sync` has no Ghostty target, so regenerate `themes/palette` from `palette/.config/palette/config.yml` by hand.

### Changed

- `palette`: the colorscheme is regenerated from the current wallpaper with `palette generate -m wal`, which keeps its coral red, teal and peach instead of the purple tint of the default `tonal` mode. Every synced target (kitty, foot, tmux, nvim, vim, sway, hypr, waybar, widgets, mako, yazi) was refreshed.

### Fixed

- `nvim`: the NORMAL, VISUAL and other lualine mode labels were dark text on a transparent background. The transparent background no longer clears the `lualine_a` mode block.

## [0.20.0] - 2026-12-09

### Added

- `nix`: one flake drives nix-darwin on lucy, standalone home-manager on any other Mac or Linux machine, and nix-on-droid on Android. `install.sh` installs Nix when it is missing and applies the configuration for the host.
- `nix`: home-manager links every package into `$HOME` (`nix/links.nix`) with out-of-store symlinks, so edits in `~/.dotfiles` take effect without a switch. A file it would replace is renamed with an `.hm-backup` suffix.
- `nix`: node 26 with npm globals in `~/.local`, and the language servers for C, Rust, Go, TypeScript, Bash, JSON, YAML and TOML.
- `kit`: `~/.config/kit/config.yml` tracks kit's extra tool sources.
- `nvim`: JSON, YAML and TOML language servers and tree-sitter parsers, and a transparent palette background.
- `shell`: the prompt shows `[nix]` inside a nix shell, and `fetch` runs fastfetch.
- `ci`: a Nix workflow that activates the links in a scratch HOME on Linux and macOS.

### Changed

- Breaking: `install.sh` no longer installs mise or its global tools. Packages come from `nix/home.nix`, and mise keeps only per-project pins.
- Breaking: home-manager creates the links instead of `tido`, so the checkout must live at `~/.dotfiles`.
- `install.sh`: installs kit from forge.facile.studio, runs `kit sync`, and adds tiroir, palette and poke with kit.
- Own repository links (dotfiles, palette, pres, poke, widgets) point to forge.facile.studio.
- `shell`, `yazi`, `j`: `EDITOR` defaults to `nvim`, and yazi opens files with it.
- `shell`: `zreload` and `zrel` source the rc file of the running shell instead of always `.zshrc`.
- `yazi`: the theme background uses the palette color.
- `nvim`: pebble.nvim installs from the forge.

### Fixed

- `nvim`: enable the Lua, C, Rust, Go, TypeScript and Bash language servers with `vim.lsp.enable`; no server was ever started before.
- `shell`: nix profiles stay ahead of Homebrew on `PATH`, and `mise activate` no longer uses `--shims`.
- `zsh`: put the kit nix profile on `PATH` in `.zprofile`.

### Removed

- Breaking: `tido`.
- Breaking: `vis`: the package, its Nix install, the `vis` wrapper function, the `cvis` alias, `palette-vis` and the `~/.config/vis` link.
- `facile`: the config package; kit replaces the facile CLI.
- `nvim`: mason and mason-lspconfig, since the servers come from Nix, and the unused paper.nvim lock entry.
- `scripts`: `scan-local-network`, replaced by ronde.
- `ci`: the separate Linux and macOS workflows, replaced by the Nix workflow.

## [0.19.0] - 2026-11-03

### Changed

- `bulle`: follow bulle 3.0. The config only holds what is local to a terminal: the server URL, trust, UI, editor, MCP servers and gates. The Bulle server owns the provider, models, persona, Matrix bot and scheduled jobs.
- `bulle`: the personal prompt is read from `BULLE_ADDITIONAL_PROMPT`, exported by tiroir, so the repo never carries it.

### Removed

- `bulle`: the `profiles/` and `jobs/` folders; models are picked from the server's list and jobs run on the server.

## [0.18.1] - 2026-10-30

### Fixed

- `bulle`: cron jobs use `~` instead of an absolute home path in `workdir` and `delivery`, so the tracked files carry no username.

## [0.18.0] - 2026-10-30

### Changed

- `bulle`: follow bulle 0.87 and the XDG base directories. The package now links `~/.config/bulle/config.yml`, `profiles/` and `jobs/` instead of `~/.bulle.yml` and `~/.bulle/`. Run `tido link bulle` after upgrading bulle; bulle itself migrates the old paths on first run.
- `bulle`: the tracked config no longer carries the Matrix identity, allow list, room id or the personal assistant prompt; Matrix is disabled by default and configured per machine.

## [0.17.0] - 2026-10-27

### Added

- `vis`: suckless text editor configuration with palette theme support, LSP client integration via `vis-lspc`, and plugins (commentary, surround, autopairs, cursors, inotify, editorconfig, goto-file).
- `mise`: install `gitu`, `fusible`, and `csvlens` via Cargo by default.
- `tmux`: toggle 45-column Yazi file manager sidebar on prefix `e`.

### Changed

- `shell`: streamline vis wrapper function and clean aliases.
- `yazi`: enable transparent background in theme.

### Fixed

- `vis`: support `vis.ui:style_define` on modern vis releases while retaining backwards compatibility with `win:style_define`.

## [0.16.0] - 2026-10-24

### Added

- `poke`: terminal Pokemon encounter and capture CLI installed by default via `facile` in `install.sh` and registered in catalog extensions.
- `zsh`: automatically roll and display a wild Pokemon encounter on shell startup with `poke spawn`.

### Changed

- `tido`: remove backup directories with `tido clean`. The `clean-backups`
  spelling was dropped.

### Removed

- `mise`: drop `cargo:pokeget` from default tool installations.

## [0.15.0] - 2026-10-19

### Added

- `setwallpaper`: after applying the image, regenerate the palette from that
  image with `palette generate <image> -s` and sync every target, so the
  terminal, editors, bar, notifications and Yazi follow the new wallpaper. A
  missing or failing `palette` only warns and leaves the wallpaper change
  intact. The Yazi theme is updated when palette 0.12.0 or newer is installed.

## [0.14.1] - 2026-10-19

### Fixed

- `install.sh`, `tido`, `setwallpaper`: run on Ubuntu's dash again. An
  unsupported `set -o pipefail` is a fatal special-builtin error there even
  behind `|| true`, so the option is now probed in a subshell and enabled only
  where the shell supports it.

## [0.14.0] - 2026-10-19

### Added

- `fonts`: ship `UndefinedNerdFont-Medium.otf`, the `undefined` monospace face
  patched with the Nerd Fonts v3.5.1 glyph set and named `Undefined Nerd Font`,
  plus the single-width `UndefinedNerdFontMono-Medium.otf` sibling named
  `Undefined Nerd Font Mono`.
- macOS support: the installer links the fonts into `~/Library/Fonts` (macOS
  does not scan `~/.local/share/fonts`), and the shell profiles only run the
  Linux-only Sway/XDG/wlroots setup on Linux.
- `install.sh`, `tido`, `palette-vis`: use `$DOTFILES` (exported by tiroir)
  when it points at a checkout, falling back to `~/.dotfiles`.
- `tido`: skip the Linux-only desktop packages (`foot`, `hypr`, `mako`,
  `niri`, `sway`, `waybar`, `widgets`) when linking every package on macOS.
- CI: a macOS job runs `tido` under the stock bash 3.2 with both the native
  and the no-`-f` `readlink`, then runs `install.sh` in a scratch `HOME`.
- CI: a Linux job runs `install.sh` in a scratch `HOME` under dash, with the
  network installers stubbed out.
- `yazi` package: `~/.config/yazi/theme.toml`, generated by `palette sync`
  (requires palette 0.12.0 or newer), so the file manager follows the same
  colors as the rest of the desktop. Yazi merges it over its built-in preset;
  restart it after a palette change.
- `install.sh`: seed the missing environment defaults in `tiroir` (`DOTFILES`,
  `WORKSPACE`, `WORKSPACE_PRO`, `BRAIN`, `NUAGE`, `PORTALS`, `HARNESS`,
  `EDITOR`, `MYBINS`, `XDG_CONFIG_HOME`) without overwriting values already in
  the store. `SCHOOL` and `NTFY_SH` keep no default.

### Changed

- `foot`, `kitty`: use `Undefined Nerd Font Mono` as the terminal font.
- `sway`: title font reads `Undefined Nerd Font`.
- `shell`: `EDITOR` defaults to `vis` in bash and zsh, and `j` opens journal
  entries with it. A pre-set `EDITOR` or `MYBINS` (for example from tiroir) is
  now respected instead of overwritten, and zsh adds `MYBINS` to `PATH` like
  bash does. The README documents every environment variable the aliases use.

### Removed

- `tido update`: the linker only creates and removes links; updating the
  checkout is left to the installer and to git.

### Fixed

- `tido`: run on macOS again. The system `/bin/sh` is bash 3.2, whose
  command-substitution parser rejected the `case` that collects shared
  directories, and BSD `readlink` has no `-f`; the linker now uses a portable
  path resolver.
- `install.sh`: resolve a symlinked `~/.dotfiles` without `readlink -f`.
- `shell`: stop prepending the Linux-only `/home/sara/.local/bin` to `PATH`.
- `scripts`: `local-ip` skips loopback so it prints the same address on macOS
  and Linux.

## [0.13.1] - 2026-10-16

### Fixed

- `widgets`: dimmed exit dialog backdrop (`window.exit-overlay`) with 65% alpha.
- `widgets`: statusbar bottom margin set to 0 to eliminate double gap beneath the
  exclusive zone, preserving an exact 10 px gap below the bar.

## [0.13.0] - 2026-10-16

### Added

- `sway`: `$mod+Shift+e` triggers the new desktop `exit` widget (`~/.local/bin/exit`)
  replacing `swaynag` with a hard-edged, palette-themed modal dialog.
- `widgets`: `exit.css` added to the versioned stylesheets package at
  `~/.config/widgets/exit.css` with zero border radius and palette styling.

### Changed

- `sway`: outer gaps set to 0 (`gaps outer 0`). Because Sway adds outer gaps to
  inner gaps (`gaps_outer + gaps_inner`), setting outer gaps to 0 ensures window
  margins to screen edges and the statusbar exclusive zone are exactly 10 px,
  matching the desktop widgets' 10 px margins.
- `widgets`: all stylesheets (`statusbar.css`, `sidebar.css`, `launcher.css`)
  enforce `border-radius: 0`. The launcher query input has a 6 px bottom margin
  and zero chrome outline.

## [0.12.0] - 2026-10-15

### Added

- `fonts`: a `Helvetica` family (Regular, Bold, Italic, Bold Italic) in the
  dotfiles-backed `~/.local/share/fonts`. The four faces are TeX Gyre Heros
  v2.004 from CTAN with only their internal name table rewritten to read
  `Helvetica`, so Typst documents written with `#text(font: "Helvetica")`
  compile with real Helvetica metrics without a single line changed.
  `fonts/LICENSE-TeXGyreHeros.txt` carries the GUST Font License next to the
  derived files and the README records the provenance.
- `widgets`: `statusbar.css` styles the pill controls (volume, brightness,
  logout) and their slider popup card in the same material as the stat chips.

### Changed

- `widgets`: the statusbar's margin and padding are now 10 px, matching the
  gaps; the empty `.workspaces` and `.stats` rules are gone.
- `shell`: the `nvim` alias calls `nvim` directly instead of `bob run latest`.
- README: the packages section documents what the `fonts` package ships.

## [0.11.0] - 2026-10-14

### Added

- `widgets` package: the user-editable stylesheets for the statusbar, sidebar
  and launcher are now versioned in the dotfiles at `~/.config/widgets/*.css`.
  Each widget watches `~/.config/widgets/<name>.css` and restyles itself in
  place when it changes, the same way it already watched `palette.css`. Copy any
  widget's `style.css` there, edit it, and the widget picks it up without a
  restart.

### Changed

- `sway`: inner and outer gaps are now 10 px everywhere, matching the widgets'
  `theme::GAP` (the bar, sidebar and launcher all inset by the same measure the
  window rectangles use on every exposed screen edge).
- README: the widgets section now documents the per-widget stylesheet hot-reload.

## [0.10.0] - 2026-10-13

### Added

- `hypr`: a Hyprland config package at `~/.config/hypr`, the twin of the sway
  config. `hyprland.conf` starts the same widgets, sets the same keybinds and
  input options, disables animations, and draws borderless windows with a 12px
  corner radius and the widgets' 6px outer gap. `palette.conf` carries the
  colors from `palette sync` (Hyprland's `rgb(RRGGBB)` spelling plus
  `$active_border`, `$inactive_border` and `$urgent_border`), and
  `wallpaper.conf` is written by `setwallpaper`.
- `setwallpaper` records the image for Hyprland in
  `~/.config/hypr/wallpaper.conf` (`exec-once = swaybg …`, included by the
  Hyprland config), the same persistence sway gets from its snippet.

### Changed

- The session default is now **Hyprland**: `~/.profile`, `~/.zprofile` and
  `~/.bash_profile` start it on tty1 instead of sway. The sway config stays
  complete, so switching back is a one-line change.
- `sway`: the config is tidied into labelled sections and the commented-out dead
  binds are gone; behaviour is unchanged.
- `install.sh`: `~/.config/hypr` is included in the backup list.

## [0.9.0] - 2026-10-13

### Added

- `mako`: a notification-daemon config package at `~/.config/mako`. `config`
  sets the size, spacing and behaviour (the `undefined` font, top-right anchored
  popups, an 8s default timeout, grouping by app), and `palette.conf` carries
  the palette colors, generated by `palette sync` and pulled in with
  `include=`. The README explains that mako and the sidebar both serve
  `org.freedesktop.Notifications`, so only one runs at a time.

### Changed

- `sway`: windows are borderless — `default_border none` and
  `default_floating_border none`. Rounded corners are not supported by stock
  sway and would need the `swayfx` fork.
- `sway`: starts `~/.local/bin/sidebar` at login so the session's notification
  daemon is running before the first notification arrives, rather than only
  once `mod+n` is first pressed.
- Every synced palette snippet (kitty, foot, tmux, nvim, vim, sway, waybar) was
  refreshed to the current `palette/config.yml`, and the recorded wallpaper was
  updated with it.
- `nvim`: the completion and core plugin specs were trimmed.

## [0.8.0] - 2026-10-13

### Added

- `setwallpaper`, a script in the `scripts` package, replaces the `setwallpaper`
  shell function. It sets the wallpaper on Wayland (sway natively, niri,
  Hyprland and any other wlr-layer-shell compositor through `swaybg`), X11
  (`feh`, `xwallpaper`, `nitrogen`, `hsetroot`), GNOME, KDE, XFCE, and macOS,
  and records the chosen image in `~/.config/wallpaper` so the choice survives a
  reload or a re-login. No shell startup is needed to change a wallpaper.
- The sway config includes `~/.config/sway/wallpaper.conf`, generated from
  `~/.config/wallpaper` by `setwallpaper`, so the wallpaper survives
  `swaymsg reload` and a restart without editing the config by hand.

### Changed

- `sway` re-applies the palette on every reload with `exec_always palette sync
  --no-reload`. Combined with the widgets' new palette hot-reload, pressing
  `mod+Shift+r` restyles the bar, sidebar and launcher in place.

## [0.7.1] - 2026-10-13

### Fixed

- `tido update` links the dotfiles exactly once. It stops after `install.sh`
  has linked and only runs its own link pass when the installer fails, instead
  of linking a second time on top of a successful install.
- `install.sh` links every package: `tido link` runs without a hardcoded list,
  so `bulle`, `palette` and `wallpapers` are linked by the installer itself
  rather than being left to `tido`'s second pass.
- `install.sh` no longer sources `~/.functions` in the final summary. That file
  is bash, and sourcing it under `sh` with `set -eu` aborted the installer with
  exit status 2, which made `tido update` treat a successful install as a
  failure and re-link.

## [0.7.0] - 2026-10-13

### Added

- `kitty`: restored `kitty.conf` with the `undefined` font, translucent window,
  remote control socket, and colors from `palette.conf`; paste confirmations
  disabled via `paste_actions`.
- Desktop widgets (statusbar, sidebar, launcher) moved to the separate
  [saravenpi/widgets](https://github.com/Saravenpi/widgets) Cargo workspace;
  the sway config starts `~/.local/bin/statusbar`, `mod+n` toggles the sidebar
  and `mod+space` opens the launcher. The facile catalog entry `widgets:`
  points at that repo.

### Changed

- Default font switched from GohuFont to `undefined` (https://undefined-medium.com)
  across sway and foot; the GohuFont file was dropped from `fonts`.
- `vim`: `.vimrc` loads the `palette` colorscheme instead of `dracula`, so the
  editor takes the same colors as the rest of the desktop.

### Removed

- `waybar`, `niri` and `rofi` packages. The sway `bar {}` block and wmenu are
  gone; widgets replaced them.

### Fixed

- `install.sh`: runs the tido link pass once per install again. The duplicate
  final re-link shipped in 0.6.0 made `tido update` link twice in a row.
- `tido update`: re-links only when the installer exited non-zero, since a
  successful installer already linked after pulling.

## [0.6.0] - 2026-10-12

### Added

- `waybar`: `style.css` imports `palette.css` and uses `@palette_bg`,
  `@palette_fg`, `@palette_cursor` and `@palette_color0`..`@palette_color15`
  instead of hard-coded hexes, so the bar follows the generated theme.
  Requires `palette` 0.7.0 or newer.

### Changed

- `install.sh`: `tiroir` and `palette` are installed only when missing, the
  palette sync also looks at `~/.config/palette/config.yml`, and the dotfiles
  are re-linked with tido after the tool installs.
- `tido update`: re-links the dotfiles itself after running install.sh, even
  when the installer exits early.

## [0.5.2] - 2026-10-11

### Changed

- `tmux`: `status.conf` sources `palette.conf` first and takes its muted grey
  from `#{@palette_color8}` instead of the hard-coded `colour242`, so `palette`
  no longer overrides the status style. Requires `palette` v0.6.0.

### Fixed

- `foot`: `palette.ini` uses the `[colors-dark]` section with `cursor=` inside
  it. foot removed `[colors]` in 1.28.0 and `[cursor] color=` in 1.26.0 and
  rejected the previous output.

## [0.5.1] - 2026-10-11

### Added

- `palette` package: canonical color scheme stored in `~/.config/palette/config.yml` generated from the modernist wallpaper.
- `foot` integration: includes `~/.config/foot/palette.ini` with dynamic ANSI colors, cursor, and selection styles.
- `sway` bar wrapper: added `~/.config/sway/bar.sh` detecting `waybar` dynamically and falling back to `swaybar`.
- `install.sh`: added `palette` to default backup list.

## [0.5.0] - 2026-10-11

### Added

- Sway stack: natural scrolling for pointer and touchpad, dynamic palette integration via `include ~/.config/sway/palette.conf`, and Waybar integration with fallback to swaybar.
- Waybar: `bar-0` identifier, `sway/workspaces` module integration, and styled workspace buttons matching the palette.
- Installer: automated setup for `facile`, `tiroir`, and `palette` CLIs by default, with automatic initial palette synchronization.
- `tido`: rewritten in pure POSIX `/bin/sh` without bashisms, process substitutions, or here-strings; added `clean-backups` command and automatic git pull in `tido update`; runs portably on BusyBox ash, dash, and sh.
- `tido` performance: parameter expansion directory parsing and cached symlink resolution eliminating subshell fork bottlenecks.
- Environment: exported `NO_AT_BRIDGE=1` and `GTK_USE_PORTAL=0` preventing GTK3 accessibility bridge and portal freezes on Alpine and VMs.
- The installer now warns at the end of a run when zsh is not the login shell, printing the exact `chsh -s` command to run. It never runs `chsh` itself: PAM needs a password and BusyBox ships no `chsh`.
- `install.sh`: removed bash dependency; executes tido via POSIX `sh`.
- `shell` package: converted `.prompt` and `.variables` to pure POSIX compliance with default sh prompt fallback.
- `sway` package: zero-dependency status command, inner/outer gaps, disabled adaptive sync, window borders, theme palette, and wallpaper configuration via `swaybg`.
- `foot` package: modern Wayland terminal emulator configured with zsh shell, GohuFont, modern `[colors-dark]` section, and matching color palette.
- `wmenu`: integrated launcher styled with the dotfiles palette.
- `fonts` package: migrated from deprecated `~/.fonts` to XDG standard `~/.local/share/fonts`.
- Shell profiles (`.zprofile`, `.bash_profile`, `.profile`, `.variables`): universal top-level `XDG_RUNTIME_DIR` initialization, anti-flicker Wayland environment flags (`WLR_NO_HARDWARE_CURSORS`, `WLR_SCENE_DISABLE_DIRECT_SCANOUT`, `WLR_DRM_NO_MODIFIERS`), automatic `WLR_RENDERER=pixman` detection in virtual machines, and auto-launch Sway on TTY1.
- `README.md`: added multi-distribution fresh install requirements (Alpine, Void, Arch, Debian) and Wayland edge cases.
- `niri` package: full standard layout, column manipulation, screenshot, and hardware keybindings.
- `rofi` package: custom dark theme matching the modernist color scheme.
- `waybar` package: custom status bar with native workspaces and window integration.
- `install.sh`: package and backup sway, foot, niri, rofi, and waybar configurations.

## [0.4.1] - 2026-10-11

### Fixed

- Restored the vendored `tmux-yank` plugin: v0.4.0's plugin trimming deleted `yank.tmux` and `scripts/` along with the upstream docs, and the follow-up commit dropped its `run-shell` line from `plugins.conf`.

## [0.4.0] - 2026-10-11

### Added

- `tido update`: re-runs `install.sh` from anywhere — pulls the checkout, re-links every package and installs the mise tools.

### Changed

- tmux configuration split into modular files: `tmux.conf` now only sources `options.conf`, `keybindings.conf`, `status.conf` and `plugins.conf` from `~/.config/tmux/`.
- tmux config entry point moved from `~/.tmux.conf` to `~/.config/tmux/tmux.conf`; the reload binding, `treload` and `ctmux` aliases follow it, and `set-clipboard` is enabled.
- Vendored tmux plugins trimmed to their runtime files: upstream CI, Vagrant, video and changelog leftovers dropped from `tmux-yank`, unused `go.mod`/`go.sum`/`filet.yml` from `tmux-agent-sidebar`.

### Removed

- `.tmux.conf` from the installer's backup list.

## [0.3.0] - 2026-10-11

### Added

- Vendored tmux plugins: `tmux-yank`, `sertren`, and `tmux-agent-sidebar` are now versioned in `~/.config/tmux/plugins` and loaded directly without TPM.
- `facile` package: versioned `~/.facile.yml` tool sources.
- `bulle` package: versioned `~/.bulle.yml`, agent profiles (`free`, `lerouteur`, `orange`), and automated jobs.

### Changed

- `tido`: displays usage help when invoked without arguments; accurately lists and reports all up-to-date paths in `list` dry-run mode.

### Removed

- TPM: dropped TPM installation and plugin sync from `install.sh` and `~/.tmux.conf`.
- `bob`: dropped Neovim version manager in favor of native system package managers (`apk`, `apt`).
- `bubble.nvim` plugin: removed from Neovim configuration.

## [0.2.0] - 2026-09-30

### Added

- Custom shell prompt: zsh loads `~/.prompt` (now versioned in the `zsh`
  package), bash builds the same prompt inline in `~/.bash_interactive`.

### Removed

- Starship: the `starship` package, `~/.bash_starship`, the mise tool entry and
  the installer fallback.

## [0.1.0] - 2026-09-30

Initial tagged release.

### Added

- Installer that links every dotfiles package into `$HOME` with `tido`, a
  dependency-free replacement for GNU Stow, backing up conflicting files
  instead of deleting them.
- mise management: the installer installs mise and every tool declared in
  `~/.config/mise/config.toml`, with the language runtimes pinned to exact
  versions.
- Custom shell prompt: zsh loads `~/.prompt`, bash builds the same prompt
  inline in `~/.bash_interactive`.
- TPM installation and automatic tmux plugin sync.
- `~/.local/bin` added to `PATH` by the bash and zsh settings.

### Changed

- `~/.dotfiles` is treated as a real checkout and fast-forwarded in place,
  never replaced by a symlink.
- The tmux-yank clipboard helper is only reported when missing; the installer
  never touches the system package manager.

[0.3.0]: https://github.com/saravenpi/dotfiles/releases/tag/v0.3.0
[0.2.0]: https://github.com/saravenpi/dotfiles/releases/tag/v0.2.0
[0.1.0]: https://github.com/saravenpi/dotfiles/releases/tag/v0.1.0
