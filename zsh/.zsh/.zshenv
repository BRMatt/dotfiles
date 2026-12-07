#
# Defines environment variables.
#
# Sourced by *every* zsh, including scripts and `zsh -c`, so keep it minimal
# and free of subprocesses. PATH lives in .zprofile: on macOS /etc/zprofile
# runs path_helper after this file and would push anything set here behind
# the system directories.
#
# Authors:
#   Sorin Ionescu <sorin.ionescu@gmail.com>
#   Matt Button <that.matt.button@gmail.com>
#
export ZDOTDIR="${ZDOTDIR:-$HOME/.zsh}"

# Ensure path arrays do not contain duplicates.
typeset -gU cdpath fpath mailpath path

export LANG="en_US.UTF-8"

# fzf's default command for listing files
export FZF_DEFAULT_COMMAND='rg --files --no-ignore-vcs --hidden'

# go proxy seems to take a long time on my computer
export GOPROXY=direct
export ASDF_GOLANG_MOD_VERSION_ENABLED=true

# Ensure that a non-login, non-interactive shell has a defined environment.
if [[ "$SHLVL" -eq 1 && ! -o LOGIN && -s "$ZDOTDIR/.zprofile" ]]; then
  source "$ZDOTDIR/.zprofile"
fi

# Machine-specific environment, not in git.
[[ -s "$ZDOTDIR/.localenv.zsh" ]] && source "$ZDOTDIR/.localenv.zsh"
