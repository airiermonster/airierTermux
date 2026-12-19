# Default text editor for airierTermux. Sourced from ~/.zshrc.
#
#   edit <file>   open a file in your default editor (Fresh unless you change it)
#   cheditor      pick another default; it applies straight away
#
# $EDITOR and $VISUAL follow the choice too, so git and other tools use it.

# The chosen editor if it's installed, otherwise the first one that is.
# Sets REPLY instead of printing, so startup doesn't spawn a subshell.
_airier_pick_editor() {
  local chosen candidate log="$HOME/.config/mytermux/editor/used.log"
  [[ -r $log ]] && chosen=$(<"$log")
  for candidate in $chosen fresh micro tilde nvim nano; do
    if (( $+commands[$candidate] )); then
      REPLY=$candidate
      return
    fi
  done
  REPLY=nano
}

_airier_editor() { _airier_pick_editor; print -r -- $REPLY }

_airier_pick_editor
export EDITOR=$REPLY VISUAL=$REPLY

edit() {
  _airier_pick_editor
  "$REPLY" "$@"
}

cheditor() {
  "$HOME/.scripts/editor/editor.sh" "$@" || return
  _airier_pick_editor
  export EDITOR=$REPLY VISUAL=$REPLY
}
