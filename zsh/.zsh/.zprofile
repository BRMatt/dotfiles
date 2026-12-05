#
# Executes commands at login pre-zshrc.
#
# Authors:
#   Sorin Ionescu <sorin.ionescu@gmail.com>
#

#
# Browser
#

if [[ "$OSTYPE" == darwin* ]]; then
  export BROWSER='open'
fi

#
# Paths
#

# Homebrew: sets HOMEBREW_*, MANPATH, INFOPATH and adds its site-functions
# to fpath so brew-installed completions are found.
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

# Set the the list of directories that cd searches.
cdpath=(
  $cdpath
)

# Set the list of directories that Zsh searches for programs.
# Personal and version-manager dirs take precedence over Homebrew, which takes
# precedence over the system. (N-/) drops entries that don't exist.
path=(
  $HOME/.local/bin
  $HOME/bin
  $HOME/local/bin
  ${ASDF_DATA_DIR:-$HOME/.asdf}/shims
  $HOME/go/bin
  $HOME/.cargo/bin
  ${HOMEBREW_PREFIX:-/opt/homebrew}/{bin,sbin}
  /usr/local/{bin,sbin}
  $path
)
path=($^path(N-/))

#
# Editors
#

if (( $+commands[nvim] )); then
  export EDITOR='nvim'
else
  export EDITOR='vim'
fi
export VISUAL="$EDITOR"
export PAGER='less'

#
# Less
#

# Set the default Less options.
# Mouse-wheel scrolling has been disabled by -X (disable screen clearing).
# Remove -X and -F (exit if the content fits on one screen) to enable it.
export LESS='-F -g -i -M -R -S -w -X -z-4'

# Set the Less input preprocessor.
if (( $+commands[lesspipe.sh] )); then
  export LESSOPEN='| /usr/bin/env lesspipe.sh %s 2>&-'
fi

#
# Temporary Files
#

if [[ ! -d "$TMPDIR" ]]; then
  export TMPDIR="/tmp/$USER"
  mkdir -p -m 700 "$TMPDIR"
fi

TMPPREFIX="${TMPDIR%/}/zsh"
if [[ ! -d "$TMPPREFIX" ]]; then
  mkdir -p "$TMPPREFIX"
fi
