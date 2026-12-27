#!/usr/bin/env zsh

#==========================#
# ****** Powerlv10k ****** #
#==========================#

# Enable Powerlevel10k instant prompt. Should stay close to the top of ~/.zshrc.
# Initialization code that may require console input (password prompts, [y/n]
# confirmations, etc.) must go above this block; everything else may go below.
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

# Prompt theme: single load. The per-user configuration (.p10k.zsh) is
# sourced at the bottom of this file, right before the instant-prompt finalize.
source "$HOME/.config/powerlevel10k/powerlevel10k.zsh-theme"

#==========================#
# ******** Export ******** #
#==========================#

# Settings FZF
export FZF_DEFAULT_OPTS='--layout=reverse --info=inline'
export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
export FZF_DEFAULT_T_COMMAND="$FZF_DEFAULT_COMMAND"
export FZF_ALT_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"

# Fix the Java Problem
export _JAVA_AWT_WM_NONREPARENTING=1

# nvm: lazy load — initialized on the first nvm/node/npm/npx invocation
export NVM_DIR="$HOME/.nvm"
_zsh_load_nvm() {
  unfunction _zsh_load_nvm nvm node npm npx
  [[ -s "$NVM_DIR/nvm.sh" ]] && \. "$NVM_DIR/nvm.sh"
}
nvm()  { _zsh_load_nvm; nvm  "$@" }
node() { _zsh_load_nvm; node "$@" }
npm()  { _zsh_load_nvm; npm  "$@" }
npx()  { _zsh_load_nvm; npx  "$@" }

# bun
export BUN_INSTALL="$HOME/.bun"

# Android SDK
export ANDROID_HOME=/opt/android_sdk

# Puppeteer
export PUPPETEER_SKIP_DOWNLOAD=1

# pyenv
export PYENV_ROOT="/opt/pyenv"

# Containers Compose
export CONTAINERS_COMPOSE="$HOME/Documents/configurations/containers-settings"

# Disable Claude Code
export OPENCODE_DISABLE_CLAUDE_CODE=1

# default editor
export EDITOR=nvim

# Virtual Environments
export VIRTUALENVS="$HOME/.local/share/.virtualenvs/"

# Gentle-AI (only the exact value "1" skips the package-local install)
export GENTLE_PI_SKIP_GENTLE_AI_INSTALL=0

# Compositor script roots, exported for interactive shells so Waybar/SwayNC
# started by hand from a shell resolve them. The compositors publish the same
# values to the systemd user manager themselves (startup.lua, 60-autostart.conf).
if [[ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]]; then
  DOTFILES_SCRIPTS="${DOTFILES_SCRIPTS:-$HOME/.config/hypr/scripts}"
  DOTFILES_USERSCRIPTS="${DOTFILES_USERSCRIPTS:-$HOME/.config/hypr/UserScripts}"
elif [[ -n "$SWAYSOCK" ]]; then
  DOTFILES_SCRIPTS="${DOTFILES_SCRIPTS:-$HOME/.config/sway/scripts}"
  DOTFILES_USERSCRIPTS="${DOTFILES_USERSCRIPTS:-$HOME/.config/sway/UserScripts}"
fi
[[ -n "${DOTFILES_SCRIPTS:-}" ]] && export DOTFILES_SCRIPTS
[[ -n "${DOTFILES_USERSCRIPTS:-}" ]] && export DOTFILES_USERSCRIPTS

#==============================#
# *********** PATH *********** #
#==============================#
# Security: drop any inherited bare "/" entry (lets cwd binaries shadow
# system ones), then dedup: keep the first occurrence of every entry
# (nested shells stay stable)
path=("$HOME/.gentle-ai/bin" ${path:#/})
typeset -U path

# Manual PATH configuration, extends the inherited system PATH.
# One entry per line; the filesystem root "/" is deliberately not included.
path+=(
  /opt/Image-ExifTool
  /opt/chrome
  /opt/containers-launcher
  /opt/HTTPie
  "$ANDROID_HOME/platform-tools"
  "$ANDROID_HOME/cmdline-tools/latest/bin"
  "$ANDROID_HOME/emulator"
  "$HOME/.cargo/bin"
  "$PYENV_ROOT/bin"
  "$BUN_INSTALL/bin"
  "$HOME/.local/share/pnpm/bin"
  "$HOME/repos/adr-tools/src"
  "$HOME/.local/bin"
)

#====================================#
# ***** History Configurations ***** #
#====================================#
HISTFILE=~/.config/zsh/.zsh_history
HISTSIZE=8000
SAVEHIST=8000

setopt EXTENDED_HISTORY
setopt HIST_IGNORE_ALL_DUPS # ignore duplication command history list
setopt HIST_IGNORE_SPACE
setopt HIST_REDUCE_BLANKS
setopt HIST_SAVE_NO_DUPS
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_VERIFY
setopt SHARE_HISTORY        # live sharing + immediate append (subsumes INC_APPEND_HISTORY)

#=============================#
# ******** Functions ******** #
#=============================#

# cd and ls after
cd() {
  builtin cd "$@" && command lsd --group-dirs=first
}

# Create a directory and cd into it
function mkcd() {
  mkdir -p "$1" && cd "$1"
}

# function to extract compress file format
function extract() {
  if [ -f "$1" ]; then
    case "$1" in
      *.tar.gz)  tar xzf "$1" ;;
      *.tar.xz)  tar xJf "$1" ;;
      *.zip)     unzip "$1" ;;
      *)         echo "Unsupported format" ;;
    esac
  else
    echo "File not found: $1"
  fi
}

# Function to search history with fzf and display readable timestamps
function fzf_history() {
  local output
  output=$(tail -n 8000 $HOME/.config/zsh/.zsh_history | awk -F';' '
    {
      timestamp = substr($1, 3)
      cmd = $2
      month = strftime("%m", timestamp)
      day = strftime("%d", timestamp)
      year = strftime("%Y", timestamp)
      time = strftime("%H:%M:%S", timestamp)
      printf "%s%s %s-%s-%s %s -> %s\n", month, day, year, month, day, time, cmd
    }
  ' | fzf --tac --tiebreak=index --query="$BUFFER" | sed 's/^.* -> //')

  # If a command is selected, place it on the command line
  if [[ -n "$output" ]]; then
    BUFFER="$output"
    CURSOR=${#BUFFER}
  fi
}

#==========================#
# ******** Plugins ******** #
#==========================#

source "$HOME/.local/share/zsh/plugins/zsh-completions/zsh-completions.plugin.zsh"
source "$HOME/.local/share/zsh/plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
source "$HOME/.local/share/zsh/plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
source "$HOME/.local/share/zsh/plugins/zsh-sudo/sudo.plugin.zsh"

#==========================#
# ****** Shell Opts ****** #
#==========================#

# Completion system
setopt GLOB_COMPLETE        # When the current word has a glob pattern, do not insert all the words resulting from the expansion but generate matches as for completion and cycle through them like MENU_COMPLETE.
setopt NOTIFY               # Report the status of background jobs immediately, rather than waiting until just before printing a prompt.
setopt NUMERIC_GLOB_SORT    # sort filenames numerically when it makes sense
setopt COMPLETE_IN_WORD     # Complete from both ends of a word.
setopt EXTENDED_GLOB        # Treat the ‘#’, ‘~’ and ‘^’ characters as part of patterns for filename generation, etc.
setopt INTERACTIVE_COMMENTS # Allow comments in interactive shells.

#==============================#
# ********** Zstyle ********** #
#==============================#
# Menu colours
zstyle ':completion:*' list-colors 'di=1;34:ln=35:so=32:pi=33:ex=31:bd=46;34:cd=43;34:su=41;30:sg=46;30:tw=42;30:ow=43;30'

# Check dir cache
[[ -d "$HOME/.config/zsh/.zcompcache" ]] || mkdir -p "$HOME/.config/zsh/.zcompcache"

# Completion
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.config/zsh/.zcompcache"
zstyle ':completion:*' rehash true
zstyle ':completion:*' verbose true
zstyle ':completion:*' insert-tab true
zstyle ':completion:*' accept-exact '*(N)'
zstyle ':completion:*' squeeze-slashes true
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*:match:*' original only
zstyle ':completion:*:-command-:*:' verbose true
zstyle ':completion::complete:*' gain-privileges 1
zstyle ':completion:*:manuals.*' insert-sections true
zstyle ':completion:*:manuals' separate-sections true
zstyle ':completion:*' completer _complete _match _approximate _ignored
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*' 'm:{a-z}={A-Z}'
zstyle ':completion:*:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s

# labels and categories
zstyle ':completion:*:matches' group 'yes'
zstyle ':completion:*:options' description 'yes'
zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*:corrections' format ' %F{green}->%F{green} %d: %e%f'
zstyle ':completion:*:*:*:*:corrections' format '%F{yellow}¡- %d (errors: %e) !-%f'
zstyle ':completion:*:*:*:*:descriptions' format '%F{cyan}-- %D %d --%f'
zstyle ':completion:*:*:*:*:messages' format '%F{purple} -- %d --%f'
zstyle ':completion:*:*:*:*:warnings' format '%F{red}¡--no matches found--!%f'

# command parameters
zstyle ':completion:*:(vim|nvim|vi|nano):*' ignored-patterns '*.(wav|mp3|flac|ogg|mp4|avi|mkv|iso|so|o|7z|zip|tar|gz|bz2|xz|rar|deb|pkg|gzip|rpm|pdf|png|jpeg|jpg|gif)'

#==============================#
# ******** Completion ******** #
#==============================#

# Use modern completion system.
# Dump younger than 24 h: reuse it and skip the rescan. Absent or older dump:
# full pass with the security audit (-i silently drops insecure directories,
# see scripts/README.md — fpath-chain dirs must stay non-group-writable).
autoload -Uz compinit
if [[ -n ~/.cache/zcompdump(#qN.mh-24) ]]; then
  compinit -C -d ~/.cache/zcompdump
else
  compinit -i -d ~/.cache/zcompdump
fi

#=============================#
# ******* Keybindings ******* #
#=============================#

bindkey -v                                      # vi key bindings
KEYTIMEOUT=5                                    # delay before switching keymaps (ms)
bindkey -M vicmd '^?' backward-delete-char      # delete char mode vicmd
bindkey -M viins '^?' backward-delete-char      # delete char mode viins
bindkey -M viins '^f' autosuggest-accept        # confirm Ctrl + f zsh-autosuggestions
bindkey -M viins '^b' backward-word             # Back word action
bindkey -M viins '^z' undo                      # Ctrl + z undo last action
bindkey -M viins '^[[Z' reverse-menu-complete   # Shift + Tab reverse menu action
bindkey -M vicmd 'y' vi-yank-and-copy           # Yank copy to wl-copy

# Ctrl+h: fuzzy history search (function defined in the Functions section;
# bound after `bindkey -v` so it lands directly in the viins keymap)
zle -N fzf_history
bindkey '^h' fzf_history

# Auxiliary function that performs the copy to wl-copy
_copy_to_wl_copy() {
  if [[ -n $CUTBUFFER ]]; then
    print -rn $CUTBUFFER | wl-copy
  fi
}

# Function vi mode yank copy to wl-copy
vi-yank-and-copy() {
  zle .vi-yank
  _copy_to_wl_copy
}
zle -N vi-yank-and-copy

# Colors
function zle-keymap-select {
  if [[ ${KEYMAP} == vicmd ]]; then
    # Normal Mode: Block cursor (\e[2 q) + Cyan color (\e]12;#00CCCC\a)
    echo -ne '\e[2 q\e]12;#00CCCC\a'
  elif [[ ${KEYMAP} == main ]] || [[ ${KEYMAP} == viins ]]; then
    # Insert Mode: Beam cursor (\e[6 q) + Magenta color (\e]12;#ff00ff \a)
    echo -ne '\e[6 q\e]12;#ff00ff \a'
  fi
}
zle -N zle-keymap-select

# The cursor displays the Insert color (Magenta).
function zle-line-init {
  echo -ne '\e[6 q\e]12;#ff00ff \a'
}
zle -N zle-line-init

#===================================#
# ***** Source Global Setting ***** #
#===================================#

# Manual pages theme (MANPAGER, LESS_TERMCAP)
source "$HOME/.config/zsh/manpages.zsh"

# Aliases
source "$HOME/.config/zsh/alias.zsh"

# zoxide (guarded: skipped when the command is absent)
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# pyenv (guarded: skipped when the command is absent)
(( $+commands[pyenv] )) && eval "$(pyenv init - zsh)"

# fzf source
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Homebrew (only when the binary exists: Arch without Linuxbrew)
if [[ -x /home/linuxbrew/.linuxbrew/bin/brew ]]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# To customize prompt, run `p10k configure` or edit ~/.p10k.zsh.
[[ ! -f ~/.p10k.zsh ]] || source ~/.p10k.zsh

# Finalize Powerlevel10k instant prompt. Should stay at the bottom of ~/.zshrc.
(( ! ${+functions[p10k-instant-prompt-finalize]} )) || p10k-instant-prompt-finalize
