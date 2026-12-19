#!/usr/bin/env zsh
#
# Smoke tests for the zsh parts of airierTermux: the prompt switcher and the
# default editor. Run by GitHub Actions; also runs anywhere with zsh:
#   zsh tests/smoke.zsh

repo=${0:A:h:h}
failed=0

check() {
  if eval "$2"; then
    print "ok   $1"
  else
    print "FAIL $1"
    failed=1
  fi
}

export HOME=$(mktemp -d)
cp -R "$repo/.scripts" "$repo/.config" "$HOME/"
cp "$repo/.zshrc" "$HOME/.zshrc"
export ZSH="$HOME/.oh-my-zsh" ZSH_CUSTOM="$repo/.oh-my-zsh/custom"

autoload -U colors && colors
setopt prompt_subst
git_prompt_info() { }  # normally from oh-my-zsh

# --- Prompt themes ----------------------------------------------------------

source "$HOME/.scripts/zsh/theme.zsh"

_airier_apply_zsh_theme ma
check "ma keeps its arrow when loaded from a function" \
  '[[ -n $ret_status && "$(print -P -- "$PROMPT")" == *➜* ]]'
check "the choice is saved in .zshrc" 'grep -q "^ZSH_THEME=\"ma\"" "$HOME/.zshrc"'
check "the choice is saved in used.log" '[[ $(<"$HOME/.config/mytermux/zsh/used.log") == ma.zsh-theme ]]'

chzsh simple
check "chzsh <name> switches the prompt" '[[ $ZSH_THEME == simple && "$(print -P -- "$PROMPT")" != *➜* ]]'
check "git prompt settings come from the new theme" '[[ $ZSH_THEME_GIT_PROMPT_CLEAN == *"]"* ]]'
check "an unknown theme is refused" '! chzsh no-such-theme > /dev/null'
check "a refused theme leaves the prompt alone" '[[ $ZSH_THEME == simple ]]'

for theme in "$ZSH_CUSTOM"/themes/*.zsh-theme; do
  check "${theme:t:r} loads without errors" "_airier_apply_zsh_theme ${theme:t:r} 2> /dev/null && [[ -n \$PROMPT ]]"
done

preview=$(zsh "$repo/.scripts/zsh/preview-prompt.zsh" ma 2> /dev/null)
check "the chzsh preview renders the prompt" '[[ $preview == *➜* ]]'

# --- Default editor ---------------------------------------------------------

mkdir -p "$HOME/bin"
for editor in fresh micro; do
  print -r -- '#!/bin/sh
echo "$(basename "$0") $*"' > "$HOME/bin/$editor"
  chmod +x "$HOME/bin/$editor"
done
path=("$HOME/bin" $path)
rehash

source "$HOME/.scripts/editor/editor.zsh"
check "Fresh is the default editor" '[[ $EDITOR == fresh && $VISUAL == fresh ]]'
check "edit opens the default editor" '[[ "$(edit notes.txt)" == "fresh notes.txt" ]]'

cheditor micro > /dev/null
check "cheditor switches \$EDITOR in this shell" '[[ $EDITOR == micro ]]'
check "edit follows the switch" '[[ "$(edit notes.txt)" == "micro notes.txt" ]]'

rm "$HOME/bin/micro"
rehash
check "a missing editor falls back to an installed one" '[[ $(_airier_editor) == fresh ]]'

rm -rf "$HOME"
exit $failed
