#=============================#
# ****** Alias Section ****** #
#=============================#

# alias for searching through ps
alias psg="ps aux | grep -v grep | grep -i -e VSZ -e"

# alias for mkdir so that it makes required parent directory
alias mkdir="mkdir -p"

# alias for yazi
alias fm='yazi'

# alias for wifi_gui
alias wifigui="nmtui-connect"

# alias for wifi_cli
alias wificli="nmcli"

# alias for grep
alias grep='grep --color=auto'

# alias for verbose cp, mv, rm
alias mv='mv -i -v'
alias cp='cp -v'
alias rm='rm -i -v'

# NOTE:add change on project zsh
# alias lsd
alias lsn='/bin/ls'
alias ls='lsd'
alias l='ls --group-dirs=first'
alias ll='ls -lh --group-dirs=first'
alias la='ls -a --group-dirs=first'
alias lla='ls -lha --group-dirs=first'
alias lt='ls --tree'

# alias bat
alias cat='/usr/bin/bat'
alias catn='/bin/cat'
alias catl='/usr/bin/bat --paging=never'

# alias mdcat
alias mdcat='/usr/bin/mdcat -p'

# alias kitty
alias vimg='kitty +kitten icat'

# nvim header
alias envim='MY_HEADER=header2 nvim'

# alias shutdown monitor
alias shutdownmon='xset dpms force off'

# sudo inherits ENV (Problemas de seguridad ojo)
# alias sudo='sudo -E'

# alias FzF
alias fzfbat='fzf --preview="bat --theme=gruvbox-dark --color=always {}"'
alias fzfnvim='nvim $(fzf --preview="bat --theme=gruvbox-dark --color=always {}")'

# alias manu-bytes git
# alias mgit='sudo -u manu-bytes git'

# enable auto complete alias mgit
compdef mgit=git

# parameters search ssh-key
KEY_GIT=(
  -c
  "core.sshCommand=ssh -i $HOME/.ssh/id_ed25519 -o IdentitiesOnly=yes -o UserKnownHostsFile=$HOME/.ssh/known_hosts"
)
