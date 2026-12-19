# Default text editor for airierTermux. Sourced from ~/.zshrc.
#
#   edit <file>   open a file in your default editor (Fresh unless you change it)
#   cheditor      pick another default; it applies straight away
#
# $EDITOR and $VISUAL follow the choice too, so git and other tools use it.

# The chosen editor if it's installed, otherwise the first one that is.
_airier_editor() {
  local chosen candidate log="$HOME/.config/mytermux/editor/used.log"
  [[ -r $log ]] && chosen=$(<"$log")
  for candidate in $chosen fresh micro tilde nvim nano; do
    if (( $+commands[$candidate] )); then
      print -r -- $candidate
      return
    fi
  done
  print -r -- nano
}

export EDITOR=$(_airier_editor)
export VISUAL=$EDITOR

edit() {
  "$(_airier_editor)" "$@"
}

cheditor() {
  "$HOME/.scripts/editor/editor.sh" "$@" || return
  export EDITOR=$(_airier_editor)
  export VISUAL=$EDITOR
}
