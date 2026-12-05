#
# Bootstrap: point zsh at ~/.zsh and load the real .zshenv from there.
# Child shells inherit ZDOTDIR and read $ZDOTDIR/.zshenv directly, so the
# real config must live in ~/.zsh, not here.
#
export ZDOTDIR="$HOME/.zsh"
source "$ZDOTDIR/.zshenv"
