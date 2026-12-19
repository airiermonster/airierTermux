# SSH helpers for airierTermux. Sourced from ~/.zshrc.
# The work happens in ~/.local/bin/airier-ssh; see `airier-ssh help`.

# One ssh-agent shared by every Termux session. With AddKeysToAgent (set in
# ~/.ssh/config.d/airier-defaults.conf) you type your key's passphrase once,
# and it's remembered until Termux closes.
_airier_ssh_agent() {
  local sock="$HOME/.ssh/agent.sock" pidfile="$HOME/.ssh/agent.pid"
  # Keep an agent that came from somewhere else, like a forwarded one.
  [[ -n $SSH_AUTH_SOCK && $SSH_AUTH_SOCK != $sock ]] && return
  if ! [[ -S $sock && -f $pidfile ]] || ! kill -0 "$(<$pidfile)" 2> /dev/null; then
    (( $+commands[ssh-agent] )) || return
    [[ -d $HOME/.ssh ]] || { mkdir -p "$HOME/.ssh" && chmod 700 "$HOME/.ssh"; }
    rm -f "$sock"
    ssh-agent -a "$sock" -s 2> /dev/null | sed -n 's/^SSH_AGENT_PID=\([0-9]*\);.*/\1/p' > "$pidfile"
  fi
  export SSH_AUTH_SOCK=$sock
}
_airier_ssh_agent

# ssh and mosh hold a wake lock while connected, so Android doesn't stop
# Termux in the background. Use `command ssh` to skip it.
ssh()  { airier-ssh run ssh "$@" }
mosh() { airier-ssh run mosh "$@" }

hosts()    { airier-ssh hosts "$@" }
hostadd()  { airier-ssh add "$@" }
hostrm()   { airier-ssh rm "$@" }
hostedit() { edit ~/.ssh/config.d/airier-hosts.conf }
sshmux()   { airier-ssh mux "$@" }
sshkey()   { airier-ssh key "$@" }
chkeys()   { airier-ssh keys "$@" }
phonessh() { airier-ssh phone "$@" }

# Tab completes saved server names.
_airier_ssh_hosts() { compadd -- ${(f)"$(airier-ssh hostnames 2> /dev/null)"} }
(( $+functions[compdef] )) && compdef _airier_ssh_hosts hosts hostrm sshmux
