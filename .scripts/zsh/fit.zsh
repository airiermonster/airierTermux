# Text that fits the screen, for airierTermux. Sourced from ~/.zshrc.
#
# 1. Help output (anything run with --help or -h, or "x help") goes through
#    fitcols, so a long description wraps under its own column instead of
#    back to the left edge. Works for every program, not just ours.
# 2. Pinch to zoom changes how many columns fit. Right after help, tldr or
#    the fetch screen, zooming lays it out again for the new size. Help is
#    re-fitted from a saved copy, so nothing runs twice; only the fetch
#    screens (ff, rxfetch), which just read, are run again.
#
#   h CMD ...    fit any command's output, e.g. h gh repo
#
# Off for one command: put a space or "command" in front, or pipe it.
# Off for good: export AIRIER_FIT=0 in ~/.zshrc before this file is sourced.

[[ ${AIRIER_FIT:-1} == 0 ]] && return
(( $+commands[python3] && $+commands[fitcols] )) || return

zmodload zsh/datetime zsh/zselect 2> /dev/null
autoload -Uz add-zsh-hook

typeset -g _airier_fit_last="" _airier_fit_kind="" _airier_fit_pid="" _airier_fit_winch=0
typeset -g _airier_fit_out="" _airier_fit_err="" _airier_fit_cols=0
typeset -g _airier_fit_copy="${TMPDIR:-${PREFIX:-}/tmp}/airier-fit-last.$$"

# h: run anything with its output fitted (preexec below does the fitting).
unalias h tldr 2> /dev/null
function h { "$@" 2>&1 }

# tldr in colour; preexec fits it.
(( $+commands[tldr] )) && function tldr { command tldr --color always "$@" }

# Should this command line's output be fitted?
_airier_fit_wanted() {
  local line=$1
  # Leave pipes, redirections and lists alone: the user decided.
  [[ $line == *[\|\<\>\;\&\`]* || $line == ' '* ]] && return 1
  local -a w
  w=(${(z)line})
  (( $#w )) || return 1
  [[ $w[1] == (command|builtin|exec|noglob|sudo|man|info|less|more) ]] && return 1
  [[ $w[1] == (h|tldr) ]] && return 0
  # These open a manual page or a pager for help; fitting would break that.
  [[ $w[1] == git && ( $w[-1] == --help || $w[2] == help ) ]] && return 1
  [[ $w[1] == npm && $w[2] == help && $#w -gt 2 ]] && return 1
  [[ $w[-1] == (--help|-help|-\?) ]] && return 0
  # -h is help for most programs, but "human-readable sizes" for these.
  [[ $w[-1] == -h && $w[1] != (df|du|free|ls|sort|duf|dust|ncdu|ps|tar) ]] && return 0
  (( $#w <= 3 )) && [[ $w[2] == help ]] && return 0
  return 1
}

# Commands that draw something sized to the screen: re-run them after a zoom.
_airier_fit_redraws() {
  [[ $1 == (ff|neo|neofetch|fastfetch|rxfetch|fetch)(| *) && $1 != *[\|\<\>\;\&]* ]]
}

_airier_fit_preexec() {
  _airier_fit_last=""
  if _airier_fit_wanted "$1"; then
    _airier_fit_last=$1 _airier_fit_kind=fit _airier_fit_cols=$COLUMNS
    # Send this command's output through fitcols. A named pipe lets the
    # prompt wait for fitcols to finish before it is drawn.
    local fifo="${TMPDIR:-${PREFIX:-}/tmp}/airier-fit.$$"
    rm -f "$fifo"
    mkfifo "$fifo" 2> /dev/null || return
    fitcols --save "$_airier_fit_copy" < "$fifo" &!
    _airier_fit_pid=$!
    exec {_airier_fit_out}>&1 {_airier_fit_err}>&2 > "$fifo" 2>&1
    rm -f "$fifo"
  elif _airier_fit_redraws "$1"; then
    _airier_fit_last=$1 _airier_fit_kind=redraw _airier_fit_cols=$COLUMNS
  fi
}

_airier_fit_precmd() {
  [[ -n $_airier_fit_out ]] || return 0
  # Back to the screen, which closes the pipe so fitcols finishes.
  exec 1>&$_airier_fit_out 2>&$_airier_fit_err {_airier_fit_out}>&- {_airier_fit_err}>&-
  _airier_fit_out="" _airier_fit_err=""
  local i
  for i in {1..200}; do
    kill -0 $_airier_fit_pid 2> /dev/null || break
    zselect -t 1 2> /dev/null
  done
}

add-zsh-hook preexec _airier_fit_preexec
# First in line, so other prompt hooks print to the screen again.
precmd_functions=(_airier_fit_precmd ${precmd_functions:#_airier_fit_precmd})

# --- Zoom: lay the last screen out again ------------------------------------

# Pinching sends many resize signals; wait until it stops for a moment.
TRAPWINCH() {
  # Only a change of width matters: the keyboard showing or hiding changes
  # the number of rows, and that shouldn't redraw anything.
  [[ -n $_airier_fit_last ]] && (( COLUMNS != _airier_fit_cols )) || return 0
  _airier_fit_winch=$EPOCHREALTIME
  ( sleep 0.4; kill -USR1 $$ 2> /dev/null ) &!
  return 0
}

TRAPUSR1() {
  (( EPOCHREALTIME - _airier_fit_winch >= 0.35 )) || return 0
  zle && zle airier-refit
  return 0
}

airier-refit() {
  # Only when the prompt is empty: never throw away what you're typing.
  [[ -z $BUFFER && -n $_airier_fit_last ]] || return 0
  (( COLUMNS != _airier_fit_cols )) || return 0
  _airier_fit_cols=$COLUMNS
  zle -I
  print -n '\e[H\e[2J'
  print -P "%F{8}› ${_airier_fit_last//\%/%%}%f"
  if [[ $_airier_fit_kind == fit ]]; then
    [[ -r $_airier_fit_copy ]] && fitcols "$_airier_fit_copy"
  else
    eval "$_airier_fit_last"
  fi
  zle reset-prompt
}
zle -N airier-refit

# Tidy up the saved copy when the shell closes.
_airier_fit_exit() { rm -f "$_airier_fit_copy" }
add-zsh-hook zshexit _airier_fit_exit
