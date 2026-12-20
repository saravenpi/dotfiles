#!/bin/bash
set -euo pipefail

dir="${1:-}"
icon="${2:-󰘬}"

[ -n "$dir" ] && [ -d "$dir" ] || exit 0

branch=$(git -C "$dir" symbolic-ref --short HEAD 2>/dev/null || git -C "$dir" rev-parse --short HEAD 2>/dev/null || true)
[ -n "$branch" ] || exit 0

pill_bg="#231e24"
icon_fg="#73b8a8"
text_fg="#cac5c7"
dirty=""
if [ -n "$(git --no-optional-locks -C "$dir" status --porcelain 2>/dev/null | head -n 1)" ]; then
    dirty="#[fg=#e49981]*"
fi

printf '#[fg=%s,bg=default]#[fg=%s,bg=%s]%s #[fg=%s]%s%s#[fg=%s,bg=default] ' "$pill_bg" "$icon_fg" "$pill_bg" "$icon" "$text_fg" "$branch" "$dirty" "$pill_bg"
