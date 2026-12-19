export ZSH=$HOME/.oh-my-zsh
ZSH_THEME="ma"
# zsh-syntax-highlighting must stay last: it wraps the keys other plugins bind.
plugins=(
  git
  zsh-fzf-history-search
  zsh-autosuggestions
  zsh-syntax-highlighting
)

# Faster startup: skip the completion permission scan on every new shell, and
# only remind about Oh My Zsh updates instead of stopping to ask.
ZSH_DISABLE_COMPFIX=true
zstyle ':omz:update' mode reminder

PATH="$PREFIX/bin:$HOME/.local/bin:$PATH"
export PATH

LINK="https://github.com/airiermonster"
export LINK

LINK_SSH="git@github.com:airiermonster"
export LINK_SSH

export TERM=xterm-256color 

source $ZSH/oh-my-zsh.sh
source $HOME/.config/lf/icons

# Tab shows a menu you can move through with the arrow keys.
zstyle ':completion:*' menu select

# Android notification when a command that took over 30 seconds finishes,
# so you can switch apps during long installs. Needs the Termux:API app.
AIRIER_NOTIFY_AFTER=30
_airier_cmd_start() { _airier_cmd=$1; _airier_cmd_t=$SECONDS }
_airier_cmd_done() {
  local ret=$? took=$(( SECONDS - ${_airier_cmd_t:-SECONDS} ))
  unset _airier_cmd_t
  (( took >= AIRIER_NOTIFY_AFTER )) && (( $+commands[termux-notification] )) || return 0
  local title="Done in ${took}s"
  (( ret )) && title="Failed after ${took}s"
  ( timeout 5 termux-notification -t "$title" -c "$_airier_cmd" &> /dev/null & )
}
autoload -Uz add-zsh-hook
add-zsh-hook preexec _airier_cmd_start
add-zsh-hook precmd _airier_cmd_done

source $HOME/.aliases
source $HOME/.scripts/zsh/theme.zsh
source $HOME/.scripts/editor/editor.zsh
source $HOME/.scripts/ssh/ssh.zsh
source $HOME/.scripts/zsh/fit.zsh
source $HOME/.scripts/zsh/android.zsh

# Skip the startup fetch when chzsh reopens the shell to switch themes.
if [[ -n $AIRIER_SKIP_AUTOSTART ]]; then
  unset AIRIER_SKIP_AUTOSTART
else
  source $HOME/.autostart
fi
