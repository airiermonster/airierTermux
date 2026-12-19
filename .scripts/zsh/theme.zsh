# Live theme switching for airierTermux. Sourced from ~/.zshrc.
#
#   chzsh            pick a prompt theme; it applies to this shell instantly
#   chzsh <name>     apply a prompt theme directly, e.g. chzsh simple
#   chtheme          one menu for colors, fonts and prompt
#
# These are functions, not scripts, so the prompt changes in the shell you
# are using. No restart and no extra shell stacked on top.

_airier_zsh_theme_dir="${ZSH_CUSTOM:-$ZSH/custom}/themes"

_airier_zsh_themes() {
  local theme
  for theme in "$_airier_zsh_theme_dir"/*.zsh-theme(N); do
    print -r -- "${theme:t:r}"
  done
  [[ -d "$_airier_zsh_theme_dir/powerlevel10k" ]] && print -r -- powerlevel10k
}

# Remember the theme for new shells: update ~/.zshrc and the used.log
# that the `zshused` alias reads.
_airier_save_zsh_theme() {
  local value=$1 log="$HOME/.config/mytermux/zsh/used.log"
  sed -i "s|^ZSH_THEME=.*|ZSH_THEME=\"$value\"|" "$HOME/.zshrc"
  mkdir -p "${log:h}"
  if [[ $value == powerlevel10k/powerlevel10k ]]; then
    print -r -- "$value" > "$log"
  else
    print -r -- "$value.zsh-theme" > "$log"
  fi
}

_airier_apply_zsh_theme() {
  local name=$1

  if [[ $name == powerlevel10k ]]; then
    _airier_save_zsh_theme powerlevel10k/powerlevel10k
    # Powerlevel10k installs its own hooks and needs a fresh shell.
    export AIRIER_SKIP_AUTOSTART=1
    exec zsh
  fi

  if [[ ! -f "$_airier_zsh_theme_dir/$name.zsh-theme" ]]; then
    print -r -- "Unknown prompt theme '$name'. Run chzsh to see the list."
    return 1
  fi

  _airier_save_zsh_theme "$name"

  # Leaving Powerlevel10k also needs a fresh shell to drop its hooks.
  if (( ${+functions[p10k]} )); then
    export AIRIER_SKIP_AUTOSTART=1
    exec zsh
  fi

  # Clear what the previous theme set, back to oh-my-zsh defaults, then load
  # the new one into this shell.
  unset -m 'ZSH_THEME_GIT_PROMPT_*'
  ZSH_THEME_GIT_PROMPT_PREFIX="git:("
  ZSH_THEME_GIT_PROMPT_SUFFIX=")"
  ZSH_THEME_GIT_PROMPT_DIRTY="*"
  ZSH_THEME_GIT_PROMPT_CLEAN=""
  PROMPT='%n@%m %~ %# '
  RPROMPT=''
  ZSH_THEME=$name

  # Themes are written to be loaded at the top level, where `local x=...`
  # makes a global. Loaded from inside this function it would vanish when the
  # function returns (ma.zsh-theme's ret_status, for one), so turn top-level
  # declarations into globals first.
  source =(sed -E 's/^(local|typeset|declare) /typeset -g /' \
    "$_airier_zsh_theme_dir/$name.zsh-theme")
}

chzsh() {
  if [[ -n $1 ]]; then
    _airier_apply_zsh_theme "$1"
    return
  fi

  if (( ! $+commands[fzf] )); then
    print "chzsh needs fzf: pkg install fzf"
    return 1
  fi

  local current=${ZSH_THEME:t} start choice
  start=$(_airier_zsh_themes | grep -nxF -- "${current%%/*}" | cut -d: -f1)

  choice=$(_airier_zsh_themes | fzf \
    --prompt "prompt › " \
    --header "now: ${current%%/*} · ↑↓ preview · Enter apply · Esc cancel" \
    --layout reverse --height 100% --cycle \
    --bind "start:pos(${start:-1})" \
    --preview "zsh '$HOME/.scripts/zsh/preview-prompt.zsh' {}" \
    --preview-window down,6,border-top)

  [[ -n $choice ]] && _airier_apply_zsh_theme "$choice"
}

chtheme() {
  local pick
  while pick=$(print -l "Colors" "Fonts" "Prompt" | fzf \
      --prompt "theme › " \
      --header "What do you want to change? · Esc when done" \
      --layout reverse --height 40% --cycle); do
    case $pick in
      Colors) "$HOME/.scripts/colorscheme/colors.sh" ;;
      Fonts)  "$HOME/.scripts/fonts/fonts.sh" ;;
      Prompt) chzsh ;;
    esac
  done
}
