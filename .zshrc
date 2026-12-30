# ~/.zshrc is a symlink; :A resolves it back into the dotfiles repo
ZPLUGINS=${${(%):-%x}:A:h}/arks-zsh.zsh
P10K_DIR=${XDG_DATA_HOME:-$HOME/.local/share}/powerlevel10k

typeset -U path fpath
path=($HOME/.blood/bin $HOME/.local/bin $HOME/.cargo/bin $HOME/.bun/bin $path)
export EDITOR=${EDITOR:-nvim}

# Must stay near the top: nothing above may print or read input
if [[ -d $P10K_DIR && -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

ZSH_CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
[[ -d $ZSH_CACHE ]] || mkdir -p $ZSH_CACHE

fpath=($ZPLUGINS/completions $fpath)

# Single compinit; the dump is rebuilt only when .zshrc or a completion directory changes
autoload -Uz compinit
() {
  local dump=$ZSH_CACHE/zcompdump-$ZSH_VERSION src
  for src in ~/.zshrc $fpath; do
    [[ $src -nt $dump ]] && { rm -f $dump $dump.zwc; break }
  done
  if [[ -f $dump ]]; then
    compinit -C -d $dump
  else
    compinit -d $dump
    zcompile $dump
  fi
}

# Source a tool's generated init code from cache; regenerated when its binary changes
_cached_init() {
  local bin=${1:c} out=$ZSH_CACHE/$1.zsh
  [[ $bin == /* ]] || return
  if [[ ! -s $out || $bin -nt $out ]]; then
    "$@" >| $out.$$ && mv -f $out.$$ $out
  fi
  source $out
}

HISTFILE=~/.histfile
HISTSIZE=5000
SAVEHIST=5000

zstyle ':completion:*' verbose true
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

setopt PROMPT_SUBST
setopt MENU_COMPLETE
setopt LIST_PACKED
setopt AUTO_LIST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt COMPLETE_IN_WORD
setopt SHARE_HISTORY
setopt APPEND_HISTORY

# Prompt: p10k when cloned, starship otherwise
if [[ -d $P10K_DIR ]]; then
  source $P10K_DIR/powerlevel10k.zsh-theme
elif (( $+commands[starship] )); then
  eval "$(starship init zsh)"
fi

# Vendored; syntax-highlighting then history-substring-search must load last
source $ZPLUGINS/zsh-autosuggestions.zsh
source $ZPLUGINS/sudo.plugin.zsh
source $ZPLUGINS/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
source $ZPLUGINS/zsh-history-substring-search.zsh

ZSH_AUTOSUGGEST_STRATEGY=(history completion)
# Bind widgets once, not before every prompt; widgets added later need _zsh_autosuggest_bind_widgets
ZSH_AUTOSUGGEST_MANUAL_REBIND=1

if [[ -d $P10K_DIR && -f ~/.p10k.zsh ]]; then
  [[ ~/.p10k.zsh -nt ~/.p10k.zsh.zwc || ! -f ~/.p10k.zsh.zwc ]] && zcompile -U ~/.p10k.zsh
  source ~/.p10k.zsh
fi

bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey '^[[1;5C' forward-word     # Ctrl + Right
bindkey '^[[1;5D' backward-word    # Ctrl + Left
bindkey '^[[1;3C' forward-word     # Alt + Right
bindkey '^[[1;3D' backward-word    # Alt + Left
bindkey '^H' backward-kill-word    # Ctrl + Backspace
bindkey '^[^?' backward-kill-word  # Alt + Backspace
bindkey '^[[3~' delete-char        # Delete
bindkey '^[[3;3~' kill-word        # Alt + Delete
bindkey '^L' clear-screen
bindkey '^_' undo                  # Zellij sends Ctrl+_ for Ctrl+Z

# Edit cmdline in buffer
autoload -Uz edit-command-line
zle -N edit-command-line
bindkey '^o' edit-command-line

# DATABASE_URL must not exist NEVER, use it in .env
[[ -n $DATABASE_URL ]] && { echo "Error: DATABASE_URL must not be set"; exit 1; }
[[ -v DATABASE_URL ]] && exit 1

# Desktop notification when a command runs longer than NOTIFY_AFTER seconds
NOTIFY_AFTER=10
NOTIFY_IGNORE=(vi vim nvim snvim less more man bat tig lazygit top htop btop watch ssh zellij tmux fzf claude codex)
zmodload zsh/datetime
autoload -Uz add-zsh-hook
_notify_preexec() { _notify_cmd=$1 _notify_full=$3 _notify_start=$EPOCHSECONDS }
_notify_precmd() {
  local code=$? start=$_notify_start
  setopt local_options extended_glob
  _notify_start=
  [[ -n $start ]] && (( EPOCHSECONDS - start > NOTIFY_AFTER )) || return 0
  local -a words=(${(z)_notify_full})
  # Skip leading VAR=value and sudo to find the program
  while [[ $words[1] == (sudo|command|[A-Za-z_][A-Za-z0-9_]#=*) ]]; do shift words; done
  (( $NOTIFY_IGNORE[(Ie)${words[1]:t}] )) && return 0
  notify-send -a zsh -- "${_notify_cmd[1,80]}" "$((EPOCHSECONDS - start))s, exit code $code" &>/dev/null </dev/null &!
}
if (( $+commands[notify-send] )) && [[ -n $WAYLAND_DISPLAY$DISPLAY && -z $SSH_CONNECTION ]]; then
  add-zsh-hook preexec _notify_preexec
  add-zsh-hook precmd _notify_precmd
fi

[[ -f ~/.profile ]] && source ~/.profile
[[ -f ~/.aliases ]] && source ~/.aliases
# .profile uses $(tty), which fails while instant prompt holds stdin
export GPG_TTY=$TTY

export MANROFFOPT="-c"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

export PNPM_HOME="$HOME/.local/share/pnpm"
path=($PNPM_HOME/bin $PNPM_HOME $path)

# Per-shell output, not cacheable. "Using Node" would trip p10k instant prompt, hence quiet.
if (( $+commands[fnm] )); then
  eval "$(fnm env --use-on-cd --log-level quiet --shell zsh)"
  export FNM_LOGLEVEL=info
fi
_cached_init zoxide init zsh
_cached_init fzf --zsh # Ctrl+R history, Ctrl+T files, Alt+C cd

if [[ -s $HOME/.bun/_bun ]]; then
  _bun() { unfunction _bun; source "$HOME/.bun/_bun"; _bun "$@" }
  compdef _bun bun
fi

[[ $TERM_PROGRAM == kiro ]] && . "$(kiro --locate-shell-integration-path zsh)"

# Load the starting directory's .envrc without status lines, which would trip p10k
# instant prompt; errors still print. Must stay last, after all PATH changes.
(( $+commands[direnv] )) && eval "$(DIRENV_LOG_FORMAT= direnv export zsh)"
_cached_init direnv hook zsh
