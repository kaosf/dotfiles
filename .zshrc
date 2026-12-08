# Prompt configuration
[ -s ~/.zshrc-prompt ] && . ~/.zshrc-prompt

# Use emacs keybindings even if our EDITOR is set to vi
bindkey -e

# Keep limited number of lines of history within the shell and save it to ~/.zsh_history:
HISTSIZE=50000
SAVEHIST=50000
HISTFILE=~/.zsh_history

# Use modern completion system
autoload -Uz compinit
compinit

zstyle ':completion:*' auto-description 'specify: %d'
zstyle ':completion:*' completer _expand _complete _correct _approximate
zstyle ':completion:*' format 'Completing %d'
zstyle ':completion:*' group-name ''
zstyle ':completion:*' menu select=2
if type dircolors > /dev/null; then
  eval "$(dircolors -b)"
fi
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' list-colors ''
zstyle ':completion:*' list-prompt %SAt %p: Hit TAB for more, or the character to insert%s
zstyle ':completion:*' matcher-list '' 'm:{a-z}={A-Z}' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=* l:|=*'
zstyle ':completion:*' menu select=long
zstyle ':completion:*' select-prompt %SScrolling active: current selection at %p%s
zstyle ':completion:*' use-compctl false
zstyle ':completion:*' verbose true

zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#)*=0=01;31'
zstyle ':completion:*:kill:*' command 'ps -u $USER -o pid,%cpu,tty,cputime,cmd'

autoload -Uz chpwd_recent_dirs cdr add-zsh-hook
add-zsh-hook chpwd chpwd_recent_dirs
zstyle ':chpwd:*' recent-dirs-max 2000
zstyle ':chpwd:*' recent-dirs-default yes
zstyle ':completion:*' recent-dirs-insert both

#setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_FIND_NO_DUPS
setopt HIST_REDUCE_BLANKS
#setopt HIST_NO_STORE
# ref. man zshoptions

alias nohist="export HISTFILE=/dev/null"

setopt share_history

[ -f ~/.envvars ] && . ~/.envvars
[ -f ~/.aliases ] && . ~/.aliases
[ -f ~/.zshrc-functions ] && . ~/.zshrc-functions
[ -f ~/.zshrc-peco ] && . ~/.zshrc-peco

# Execute 'ls' anytime after 'cd'
cd() { builtin cd "$@" && ls; }

# use "colordiff" if it exists
if type colordiff > /dev/null 2>&1; then alias diff=colordiff; fi

# Use "ccat" if it exists
# ref.
#   http://qiita.com/maeda1991/items/896f344921a6dab393d0
#   https://github.com/jingweno/ccat
if type ccat > /dev/null 2>&1; then alias cat=ccat; fi

# 'cd ..' with C-u
# ref. https://github.com/takeshik/configurations/commit/5a0b93462266c696a43cd4e32da5008987afb5cf#zsh/zshrc
# Silent style `cdup`
# cdup() { echo; cd ..; zle reset-prompt; }
# Explicit style `cdup`
cdup() { BUFFER="cd .."; zle accept-line; }
zle -N cdup
bindkey "^u" cdup

if [ -f $HOME/.cdd-source ]; then
  source $HOME/.cdd-source
  chpwd() { _cdd_chpwd }
fi

alias ismac='which sw_vers > /dev/null 2>&1'
! ismac && [ -f ~/.zshrc-warnings ] && . ~/.zshrc-warnings

if which nvim > /dev/null 2>&1; then
  alias vizshhistory="nvim -c 'e ++enc=utf-8' ~/.zsh_history"
else
  alias vizshhistory="vim -c 'e ++enc=utf-8' ~/.zsh_history"
fi
# if which busybox > /dev/null 2>&1; then
#   alias vizshhistory="busybox vi ~/.zsh_history"
# else
#   alias vizshhistory="vi -u /dev/null ~/.zsh_history"
# fi

if which code > /dev/null 2>&1; then
  alias codezshhistory="code ~/.zsh_history"
else
  alias codezshhistory="echo No VSCode"
fi

#export ASDF_DATA_DIR="$HOME/.asdf"
export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"
asdfcompletions() {
  fpath=(${ASDF_DATA_DIR:-$HOME/.asdf}/completions $fpath)
  autoload -Uz compinit && compinit
  # Too much time to run this. Run `asdfcompletions` manually on using asdf.
}

# Enable direnv
if which direnv > /dev/null 2>&1; then
  eval "$(direnv hook zsh)"
fi

if [ -z $ANTIGEN_DISABLE ]; then
  # Antigen
  # Install by
  # curl -L git.io/antigen > ~/.antigen.zsh
  # ref. https://antigen.sharats.me/
  # ref. checksum https://github.com/zsh-users/antigen/releases/tag/v2.3.0
  # ref. checksum commit hash (verified) https://github.com/zsh-users/antigen/commit/235311dbd282bd18dce1e965b3e9ffb13af04da2
  if [ -f $HOME/.antigen.zsh ] && sha256sum --quiet -c <(echo '0f4e32690e75ec2839dacfc2f63447a2a1fe80767f24a1210fa318ff2ae5035e  '$HOME'/.antigen.zsh'); then
    source $HOME/.antigen.zsh
    # ref. https://github.com/zsh-users/zsh-autosuggestions
    antigen bundle zsh-users/zsh-autosuggestions
    antigen apply
    # ref. https://github.com/zsh-users/zsh-completions#using-zsh-frameworks
    antigen bundle zsh-users/zsh-completions
  fi
fi

if [ -f ~/.zshrc-local ]; then source ~/.zshrc-local; fi
if [ -f ~/.aliases-local ]; then source ~/.aliases-local; fi

# For profile
#if (which zprof > /dev/null 2>&1) ;then
#  zprof
#fi
#
# Add the following line to the beggining of .zshenv.
#zmodload zsh/zprof && zprof
#
# ref. https://qiita.com/vintersnow/items/7343b9bf60ea468a4180
