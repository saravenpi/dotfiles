[[ $- == *i* ]] || return

export PATH="$HOME/Code/Facile/kori.nvim/bin:$PATH"

for file in \
    "$HOME/.prompt" \
    "$HOME/.variables" \
    "$HOME/.functions" \
    "$HOME/.zsh_settings" \
    "$HOME/.zsh_interactive" \
    "$HOME/.aliases"
do
    [ -s "$file" ] && . "$file"
done

command -v poke >/dev/null 2>&1 && poke spawn

command -v journal_check >/dev/null 2>&1 && journal_check
