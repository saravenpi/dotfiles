#!/bin/bash
set -euo pipefail

dir="${1:-}"
icon="${2:-󰘬}"

[ -n "$dir" ] && [ -d "$dir" ] || exit 0

branch=$(git -C "$dir" symbolic-ref --short HEAD 2>/dev/null || git -C "$dir" rev-parse --short HEAD 2>/dev/null || true)
[ -n "$branch" ] || exit 0

dirty=""
if [ -n "$(git --no-optional-locks -C "$dir" status --porcelain 2>/dev/null | head -n 1)" ]; then
    dirty="#[fg=yellow]*#[default]"
fi

printf '#[fg=green]%s#[default] %s%s  #[fg=#{@palette_color8}]│#[default]  ' "$icon" "$branch" "$dirty"
