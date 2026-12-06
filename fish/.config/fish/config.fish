# Fish config. Mirrors zsh/.zsh/{.zshenv,.zprofile,.zshrc}.
#
# config.fish runs for every fish, scripts included: keep the top cheap and put
# anything only an interactive shell needs inside `status is-interactive`.
# On macOS, fish runs path_helper for login shells *before* this file, so
# paths prepended here stay in front of the system directories.

#
# Environment
#

set -gx LANG en_US.UTF-8
set -gx PAGER less
# Mouse-wheel scrolling has been disabled by -X (disable screen clearing).
# Remove -X and -F (exit if the content fits on one screen) to enable it.
set -gx LESS '-F -g -i -M -R -S -w -X -z-4'
set -gx FZF_DEFAULT_COMMAND 'rg --files --no-ignore-vcs --hidden'

# go proxy seems to take a long time on my computer
set -gx GOPROXY direct
set -gx ASDF_GOLANG_MOD_VERSION_ENABLED true

if test -d /System/Library/CoreServices # macOS, without forking uname
    set -gx BROWSER open
end

#
# Paths
#

# Homebrew: HOMEBREW_*, PATH, MANPATH, INFOPATH. Skipped when inherited from a
# parent shell, as `brew shellenv` costs ~25ms.
if not set -q HOMEBREW_PREFIX; and test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv fish | source
end

# Personal and version-manager dirs take precedence over Homebrew and the
# system. --global keeps this out of universal variables, so the config stays
# the source of truth; fish_add_path skips dirs that don't exist and --move
# de-duplicates.
set -q ASDF_DATA_DIR; or set -l ASDF_DATA_DIR $HOME/.asdf
fish_add_path --global --move --path \
    $HOME/.local/bin \
    $HOME/bin \
    $HOME/local/bin \
    $ASDF_DATA_DIR/shims \
    $HOME/go/bin \
    $HOME/.cargo/bin

#
# Editors
#

if command -q nvim
    set -gx EDITOR nvim
else
    set -gx EDITOR vim
end
set -gx VISUAL $EDITOR

#
# Interactive only
#

if status is-interactive
    set -g fish_greeting

    # zsh ends up in vi mode because $EDITOR contains "vi"; fish defaults to
    # emacs bindings. Uncomment to match.
    # fish_vi_key_bindings

    alias ll 'ls -alF'
    alias tailscale /Applications/Tailscale.app/Contents/MacOS/Tailscale

    # Completions for tools that don't install one for fish. Generated into
    # the cache (not this repo) and regenerated only when the binary changes.
    set -l comp_dir $__fish_cache_dir/completions
    mkdir -p $comp_dir
    for cmd in docker kubectl starship
        command -q $cmd; or continue
        set -l out $comp_dir/$cmd.fish
        set -l bin (path resolve (command -v $cmd))
        if not test -s $out; or test (path mtime $bin) -gt (path mtime $out)
            switch $cmd
                case starship
                    starship completions fish >$out 2>/dev/null
                case '*'
                    $cmd completion fish >$out 2>/dev/null
            end
            or rm -f $out
        end
    end
    set -p fish_complete_path $comp_dir

    # asdf golang plugin: set GOROOT/GOPATH/GOBIN for the active Go version.
    # The plugin's set-env.fish runs `asdf which go` (~15ms) before every
    # prompt; the version only changes with the directory, so run it on cd.
    if test -d $ASDF_DATA_DIR/plugins/golang
        function __asdf_update_golang_env --on-variable PWD
            set -l go_bin (asdf which go 2>/dev/null); or return
            set -l goroot (path dirname (path dirname (path resolve $go_bin)))
            set -gx GOROOT $goroot
            set -gx GOPATH (path dirname $goroot)/packages
            set -gx GOBIN (path dirname $goroot)/bin
        end
        __asdf_update_golang_env
    end

    command -q fzf; and fzf --fish | source
    command -q zoxide; and zoxide init fish | source
    command -q starship; and starship init fish | source
end

# Machine-specific overrides, not in git.
test -f $__fish_config_dir/local.fish; and source $__fish_config_dir/local.fish
