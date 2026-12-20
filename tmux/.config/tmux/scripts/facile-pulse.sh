#!/bin/bash
set -euo pipefail

export PATH="$HOME/.local/bin:$HOME/.local/state/kit/nix-profile/bin:$PATH"

cache_dir="${XDG_CACHE_HOME:-$HOME/.cache}"
cache_file="$cache_dir/tmux-facile-pulse"
lock_dir="$cache_dir/tmux-facile-pulse.lock"
ttl=60

file_mtime() {
    stat -f %m "$1" 2>/dev/null || stat -c %Y "$1" 2>/dev/null || echo 0
}

refresh() {
    mkdir -p "$cache_dir"
    if ! mkdir "$lock_dir" 2>/dev/null; then
        now=$(date +%s)
        lock_age=$((now - $(file_mtime "$lock_dir")))
        if [ "$lock_age" -lt 120 ]; then
            return 0
        fi
        rmdir "$lock_dir" 2>/dev/null || return 0
        mkdir "$lock_dir" 2>/dev/null || return 0
    fi
    trap 'rmdir "$lock_dir" 2>/dev/null || true' EXIT

    pill_bg="#231e24"
    parts=()

    if command -v sablier >/dev/null 2>&1; then
        sablier_out=$(sablier status 2>/dev/null || true)
        case "$sablier_out" in
            *" Running ["*)
                elapsed=${sablier_out%% *}
                project=${sablier_out#*[}
                project=${project%]}
                parts+=("#[fg=${pill_bg},bg=default]#[fg=#73b8a8,bg=${pill_bg}]󱎫 ${elapsed} ${project}#[fg=${pill_bg},bg=default]")
                ;;
            *" Paused ["*)
                elapsed=${sablier_out%% *}
                project=${sablier_out#*[}
                project=${project%]}
                parts+=("#[fg=${pill_bg},bg=default]#[fg=#e49981,bg=${pill_bg}]󱎫 ${elapsed} ${project} (paused)#[fg=${pill_bg},bg=default]")
                ;;
        esac
    fi

    if command -v sonde >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
        sonde_json=$(sonde status --json 2>/dev/null || true)
        if [ -n "$sonde_json" ]; then
            down_count=$(printf '%s' "$sonde_json" | jq '[.[] | select(.status == "down")] | length' 2>/dev/null || true)
            if [ -n "$down_count" ]; then
                if [ "$down_count" -gt 0 ]; then
                    parts+=("#[fg=${pill_bg},bg=default]#[fg=#e39792,bg=${pill_bg}]󰀨 ${down_count} down#[fg=${pill_bg},bg=default]")
                else
                    parts+=("#[fg=${pill_bg},bg=default]#[fg=#73b8a8,bg=${pill_bg}]󰗠 ${down_count} down#[fg=${pill_bg},bg=default]")
                fi
            fi
        fi
    fi

    if command -v courrier >/dev/null 2>&1 && command -v jq >/dev/null 2>&1; then
        courrier_json=$(courrier triage --all --unread --limit 1 --json 2>/dev/null || true)
        if [ -n "$courrier_json" ]; then
            unread_count=$(printf '%s' "$courrier_json" | jq '.total // 0' 2>/dev/null || true)
            if [ -n "$unread_count" ] && [ "$unread_count" -gt 0 ]; then
                parts+=("#[fg=${pill_bg},bg=default]#[fg=#70b7b7,bg=${pill_bg}]󰇮 ${unread_count}#[fg=${pill_bg},bg=default]")
            fi
        fi
    fi

    tmp_file="$cache_file.tmp.$$"
    if [ "${#parts[@]}" -gt 0 ]; then
        out=""
        for part in "${parts[@]}"; do
            out="${out:+${out} }${part}"
        done
        printf '%s \n' "$out" >"$tmp_file"
    else
        : >"$tmp_file"
    fi
    mv "$tmp_file" "$cache_file"
}

if [ "${1:-}" = "--refresh" ]; then
    refresh
    exit 0
fi

if [ -f "$cache_file" ]; then
    cat "$cache_file"
    now=$(date +%s)
    age=$((now - $(file_mtime "$cache_file")))
    if [ "$age" -ge "$ttl" ]; then
        "$0" --refresh >/dev/null 2>&1 &
    fi
else
    "$0" --refresh >/dev/null 2>&1 &
fi
