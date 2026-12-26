sudo-command-line() {
    [[ -z $BUFFER ]] && zle up-history
    if [[ $BUFFER == sudo\ * ]]; then
        LBUFFER="${LBUFFER#sudo }"
    elif [[ $BUFFER == sudoedit\ * ]]; then
        LBUFFER="${LBUFFER#sudoedit }"
        LBUFFER="$EDITOR $LBUFFER"
    else
        LBUFFER="sudo $LBUFFER"
    fi
}

zle -N sudo-command-line

# Defined shortcut keys: [Ctrl] [/]
bindkey -M emacs '^_' sudo-command-line
bindkey -M vicmd '^_' sudo-command-line
bindkey -M viins '^_' sudo-command-line

