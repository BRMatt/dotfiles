#
# Executes commands at the start of an interactive session.
#
# Authors:
#   Sorin Ionescu <sorin.ionescu@gmail.com>
#
# To profile startup: `zmodload zsh/zprof` at the top, `zprof` at the bottom.

# The terminal owns $TERM; only upgrade the bare value some emulators send.
[[ "$TERM" == xterm ]] && export TERM=xterm-256color

#
# Completions
#

# Completions for tools that don't install one into a site-functions dir.
# Each is generated once and regenerated only when the binary is newer than
# the cached file, so this costs a few stat()s per shell. Must be on fpath
# before Prezto's completion module runs compinit.
() {
  local dir="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/completions"
  local -A gen=(
    docker   'docker completion zsh'
    kubectl  'kubectl completion zsh'
    starship 'starship completions zsh'
  )
  local cmd out
  [[ -d "$dir" ]] || mkdir -p "$dir"
  for cmd in ${(k)gen}; do
    (( $+commands[$cmd] )) || continue
    out="$dir/_$cmd"
    if [[ ! -s "$out" || "${commands[$cmd]:A}" -nt "$out" ]]; then
      eval "${gen[$cmd]}" >| "$out" 2>/dev/null || rm -f "$out"
    fi
  done
  fpath=("$dir" $fpath)
}

# Machine-specific setup that must run before compinit (e.g. extra fpath), not in git.
[[ -s "$ZDOTDIR/.localrc.pre.zsh" ]] && source "$ZDOTDIR/.localrc.pre.zsh"

#
# Prezto (its completion module runs compinit; don't call compinit again)
#

if [[ -s "$ZDOTDIR/.zprezto/init.zsh" ]]; then
  source "$ZDOTDIR/.zprezto/init.zsh"
fi

#
# Aliases
#

alias ll='ls -alF'
alias tailscale='/Applications/Tailscale.app/Contents/MacOS/Tailscale'

#
# Tools
#

# asdf golang plugin: sets GOROOT/GOPATH/GOBIN for the active Go version.
# The plugin re-runs `asdf which go` before every prompt (~15ms each); the Go
# version only changes with the directory, so run it on cd instead.
if [[ -s "${ASDF_DATA_DIR:-$HOME/.asdf}/plugins/golang/set-env.zsh" ]]; then
  source "${ASDF_DATA_DIR:-$HOME/.asdf}/plugins/golang/set-env.zsh"
  add-zsh-hook -d precmd asdf_update_golang_env
  add-zsh-hook chpwd asdf_update_golang_env
  asdf_update_golang_env
fi

(( $+commands[fzf] )) && source <(fzf --zsh)
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"
(( $+commands[starship] )) && eval "$(starship init zsh)"

# Machine-specific overrides, not in git.
[[ -s "$ZDOTDIR/.localrc.zsh" ]] && source "$ZDOTDIR/.localrc.zsh"
