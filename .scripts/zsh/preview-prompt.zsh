#!/usr/bin/env zsh
#
# Show how a prompt theme looks. Used by the chzsh preview pane.
# Usage: zsh preview-prompt.zsh <theme name>

name=$1
ZSH=${ZSH:-$HOME/.oh-my-zsh}
theme_dir="${ZSH_CUSTOM:-$ZSH/custom}/themes"

print
if [[ $name == powerlevel10k ]]; then
  print "  Powerlevel10k: configured by ~/.p10k.zsh (run p10k configure)."
  print "  Applying it opens a fresh shell."
  exit 0
fi

autoload -U colors && colors
setopt prompt_subst

# The pieces of oh-my-zsh the themes use: colors, $FG[...] and git_prompt_info.
for lib in spectrum theme-and-appearance git prompt_info_functions; do
  [[ -f "$ZSH/lib/$lib.zsh" ]] && source "$ZSH/lib/$lib.zsh"
done 2> /dev/null

source "$theme_dir/$name.zsh-theme" 2> /dev/null

cd "$HOME" 2> /dev/null
print -P -- "  ${PROMPT}ls -la"
[[ -n $RPROMPT ]] && print -P -- "  right side: ${RPROMPT}"
print -P -- "  ${PROMPT}"
