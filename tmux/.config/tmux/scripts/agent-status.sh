#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/tmux-agent-state"

valid_state() {
    case "${1:-}" in
        working|waiting|done|idle) return 0 ;;
        *) return 1 ;;
    esac
}

option_or() {
    local opt="$1" fallback="$2" val
    val="$(tmux show-option -gqv "$opt" 2>/dev/null || true)"
    printf '%s' "${val:-$fallback}"
}

state_icon() {
    case "${1:-}" in
        working) printf '#[fg=%s]󰦖 ' "$(option_or @palette_color3 '#e49981')" ;;
        waiting) printf '#[fg=%s]󰂞 ' "$(option_or @palette_color1 '#e39792')" ;;
        done)    printf '#[fg=%s]󰄬 ' "$(option_or @palette_color2 '#73b8a8')" ;;
        idle)    printf '#[fg=%s]󰚩 ' "$(option_or @palette_color8 '#726b73')" ;;
    esac
}

has_child_matching() {
    local ppid="$1" pattern="$2" child comm
    for child in $(pgrep -P "$ppid" 2>/dev/null || true); do
        comm="$(ps -o comm= -p "$child" 2>/dev/null || true)"
        if [[ "$comm" =~ $pattern ]]; then
            return 0
        fi
    done
    return 1
}

is_agent_pane() {
    local cmd="$1" ppid="$2"
    case "$cmd" in
        claude|agy|bulle) return 0 ;;
    esac
    has_child_matching "$ppid" '(claude|agy|bulle)'
}

is_editor_pane() {
    local cmd="$1" ppid="$2"
    case "$cmd" in
        nvim|vim|vi|vis|hx|helix|kak|kakoune|nano|micro|emacs) return 0 ;;
    esac
    has_child_matching "$ppid" '(^|/)(n?vim|vi|vis|hx|helix|kak|kakoune|nano|micro|emacs)$'
}

is_shell_idle() {
    case "$1" in
        zsh|bash|sh|fish|-zsh|-bash|-sh|-fish) return 0 ;;
        *) return 1 ;;
    esac
}

is_nix_shell() {
    local ppid="$1" pids="$1" child
    for child in $(pgrep -P "$ppid" 2>/dev/null || true); do
        pids="${pids},${child}"
    done
    ps eww -p "$pids" 2>/dev/null | grep -Eq '(^|[[:space:]])(IN_NIX_SHELL=(impure|pure)|(NIX_GCROOT|NIX_BUILD_TOP)=[^[:space:]]*nix-shell[^[:space:]]*)([[:space:]]|$)'
}

pane_icon() {
    local pane_id="$1" pcmd="$2" ppid="$3" state=""
    if [ -f "$STATE_DIR/$pane_id.state" ]; then
        state="$(cat "$STATE_DIR/$pane_id.state" 2>/dev/null || true)"
        if valid_state "$state" && is_agent_pane "$pcmd" "$ppid"; then
            state_icon "$state"
            return 0
        fi
    fi
    if is_agent_pane "$pcmd" "$ppid"; then
        state_icon "idle"
        return 0
    fi
    if is_editor_pane "$pcmd" "$ppid"; then
        printf '#[fg=%s]%s ' "$(option_or @palette_color8 '#726b73')" "$(option_or @editor_icon '')"
        return 0
    fi
    if [ "$pcmd" = "ssh" ]; then
        printf '#[fg=%s]%s ' "$(option_or @palette_color5 '#bf9fd4')" "$(option_or @ssh_icon '')"
        return 0
    fi
    local shell_color
    if is_shell_idle "$pcmd"; then
        shell_color="$(option_or @palette_color8 '#726b73')"
    else
        shell_color="$(option_or @palette_color3 '#e49981')"
    fi
    if is_nix_shell "$ppid"; then
        printf '#[fg=%s]%s ' "$shell_color" "$(option_or @nix_icon '󱄅')"
        return 0
    fi
    printf '#[fg=%s]%s ' "$shell_color" "$(option_or @shell_icon '')"
}

sync_window() {
    local win="$1" icons="" p pcmd ppid current
    [ -n "$win" ] || return 0
    while IFS='|' read -r p pcmd ppid; do
        [ -n "$p" ] || continue
        icons="${icons}$(pane_icon "$p" "$pcmd" "$ppid")"
    done < <(tmux list-panes -t "$win" -F '#{pane_id}|#{pane_current_command}|#{pane_pid}' 2>/dev/null || true)

    current="$(tmux show-options -wqv -t "$win" @pane_icons 2>/dev/null || true)"
    [ "$icons" = "$current" ] && return 1
    if [ -n "$icons" ]; then
        tmux set-option -wq -t "$win" @pane_icons "$icons" 2>/dev/null || true
    else
        tmux set-option -wuq -t "$win" @pane_icons 2>/dev/null || true
    fi
    return 0
}

sync_all() {
    local win changed=0
    while IFS= read -r win; do
        [ -n "$win" ] || continue
        if sync_window "$win"; then
            changed=1
        fi
    done < <(tmux list-windows -a -F '#{window_id}' 2>/dev/null || true)
    [ "$changed" -eq 1 ] && tmux refresh-client -S 2>/dev/null || true
}

cmd="${1:-}"
[ -n "$cmd" ] || exit 0
shift || true

case "$cmd" in
    set)
        status="${1:-}"
        valid_state "$status" || exit 0
        pane_id="${2:-${TMUX_PANE:-}}"
        [ -n "$pane_id" ] || exit 0
        win="$(tmux display-message -p -t "$pane_id" '#{window_id}' 2>/dev/null || true)"
        [ -n "$win" ] || exit 0
        mkdir -p "$STATE_DIR"
        printf '%s\n' "$status" > "$STATE_DIR/$pane_id.state"
        sync_window "$win" || true
        tmux refresh-client -S 2>/dev/null || true
        ;;
    clear)
        pane_id="${1:-${TMUX_PANE:-}}"
        [ -n "$pane_id" ] || exit 0
        win="$(tmux display-message -p -t "$pane_id" '#{window_id}' 2>/dev/null || true)"
        rm -f "$STATE_DIR/$pane_id.state"
        [ -n "$win" ] && { sync_window "$win" || true; }
        tmux refresh-client -S 2>/dev/null || true
        ;;
    sync)
        win="${1:-}"
        if [ -n "$win" ]; then
            if sync_window "$win"; then
                tmux refresh-client -S 2>/dev/null || true
            fi
        else
            sync_all
        fi
        ;;
    prune)
        shopt -s nullglob
        files=("$STATE_DIR"/*.state)
        if [ "${#files[@]}" -gt 0 ]; then
            pane_list="$(tmux list-panes -a -F '#{pane_id}|#{window_id}|#{pane_current_command}|#{pane_pid}' 2>/dev/null || true)"
            for f in "${files[@]}"; do
                pane_id="$(basename "$f" .state)"
                row="$(printf '%s\n' "$pane_list" | awk -F'|' -v p="$pane_id" '$1 == p { print; exit }')"
                if [ -z "$row" ]; then
                    rm -f "$f"
                    continue
                fi
                IFS='|' read -r _ _ pcmd ppid <<< "$row"
                if ! is_agent_pane "$pcmd" "$ppid"; then
                    rm -f "$f"
                fi
            done
        fi
        sync_all
        ;;
esac
