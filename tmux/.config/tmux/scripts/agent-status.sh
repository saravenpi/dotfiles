#!/usr/bin/env bash
set -euo pipefail

STATE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/tmux-agent-state"

valid_state() {
    case "${1:-}" in
        working|waiting|done|idle) return 0 ;;
        *) return 1 ;;
    esac
}

color_for() {
    local opt="$1" fallback="$2" val
    val="$(tmux show-option -gqv "$opt" 2>/dev/null || true)"
    printf '%s' "${val:-$fallback}"
}

state_icon() {
    case "${1:-}" in
        working) printf '#[fg=%s]󰦖 ' "$(color_for @palette_color3 '#e49981')" ;;
        waiting) printf '#[fg=%s]󰂞 ' "$(color_for @palette_color1 '#e39792')" ;;
        done)    printf '#[fg=%s]󰄬 ' "$(color_for @palette_color2 '#73b8a8')" ;;
        idle)    printf '#[fg=%s]󰚩 ' "$(color_for @palette_color8 '#726b73')" ;;
    esac
}

is_agent_pane() {
    local cmd="$1" ppid="$2" child
    case "$cmd" in
        claude|agy|bulle) return 0 ;;
    esac
    for child in $(pgrep -P "$ppid" 2>/dev/null || true); do
        case "$(ps -o comm= -p "$child" 2>/dev/null || true)" in
            *claude*|*agy*|*bulle*) return 0 ;;
        esac
    done
    return 1
}

sync_window() {
    local win="$1" icons="" p s
    [ -n "$win" ] || return 0
    while IFS= read -r p; do
        [ -n "$p" ] || continue
        [ -f "$STATE_DIR/$p.state" ] || continue
        s="$(cat "$STATE_DIR/$p.state" 2>/dev/null || true)"
        valid_state "$s" || continue
        icons="${icons}$(state_icon "$s")"
    done < <(tmux list-panes -t "$win" -F '#{pane_id}' 2>/dev/null || true)

    if [ -n "$icons" ]; then
        tmux set-option -wq -t "$win" @agent_icons "$icons" 2>/dev/null || true
    else
        tmux set-option -wuq -t "$win" @agent_icons 2>/dev/null || true
    fi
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
        sync_window "$win"
        tmux refresh-client -S 2>/dev/null || true
        ;;
    clear)
        pane_id="${1:-${TMUX_PANE:-}}"
        [ -n "$pane_id" ] || exit 0
        win="$(tmux display-message -p -t "$pane_id" '#{window_id}' 2>/dev/null || true)"
        rm -f "$STATE_DIR/$pane_id.state"
        [ -n "$win" ] && sync_window "$win"
        tmux refresh-client -S 2>/dev/null || true
        ;;
    prune)
        shopt -s nullglob
        files=("$STATE_DIR"/*.state)
        [ "${#files[@]}" -gt 0 ] || exit 0
        pane_list="$(tmux list-panes -a -F '#{pane_id}|#{window_id}|#{pane_current_command}|#{pane_pid}' 2>/dev/null || true)"
        changed=0
        dirty_wins=""
        state_wins=""
        for f in "${files[@]}"; do
            pane_id="$(basename "$f" .state)"
            row="$(printf '%s\n' "$pane_list" | awk -F'|' -v p="$pane_id" '$1 == p { print; exit }')"
            if [ -z "$row" ]; then
                rm -f "$f"
                changed=1
                continue
            fi
            IFS='|' read -r _ win pcmd ppid <<< "$row"
            if ! is_agent_pane "$pcmd" "$ppid"; then
                rm -f "$f"
                dirty_wins="${dirty_wins} ${win}"
                changed=1
                continue
            fi
            state_wins="${state_wins} ${win}"
        done
        while IFS='|' read -r win aicons; do
            if [ "$changed" -eq 1 ] && [ -n "$aicons" ]; then
                dirty_wins="${dirty_wins} ${win}"
            elif [ -n "$aicons" ] && [[ " ${state_wins} " != *" ${win} "* ]]; then
                dirty_wins="${dirty_wins} ${win}"
                changed=1
            elif [ -z "$aicons" ] && [[ " ${state_wins} " == *" ${win} "* ]]; then
                dirty_wins="${dirty_wins} ${win}"
                changed=1
            fi
        done < <(tmux list-windows -a -F '#{window_id}|#{@agent_icons}' 2>/dev/null || true)
        if [ "$changed" -eq 1 ]; then
            for win in $(printf '%s\n' $dirty_wins | sort -u); do
                sync_window "$win"
            done
            tmux refresh-client -S 2>/dev/null || true
        fi
        ;;
esac
