# Nushell config. Mirrors zsh/.zsh/{.zshenv,.zprofile,.zshrc} and fish.
#
# On macOS Nushell reads this from ~/Library/Application Support/nushell, which
# is also its data dir: history, generated autoload scripts and the plugin
# registry are written next to this file, and are gitignored.

#
# Environment
#

$env.LANG = 'en_US.UTF-8'
$env.PAGER = 'less'
# Mouse-wheel scrolling has been disabled by -X (disable screen clearing).
# Remove -X and -F (exit if the content fits on one screen) to enable it.
$env.LESS = '-F -g -i -M -R -S -w -X -z-4'
$env.FZF_DEFAULT_COMMAND = 'rg --files --no-ignore-vcs --hidden'

# go proxy seems to take a long time on my computer
$env.GOPROXY = 'direct'
$env.ASDF_GOLANG_MOD_VERSION_ENABLED = 'true'

if $nu.os-info.name == 'macos' {
    $env.BROWSER = 'open'
}

#
# Paths
#

# Nushell doesn't run macOS path_helper or `brew shellenv` for us, so a shell
# started straight from the terminal only has launchd's minimal PATH.
if ('/opt/homebrew/bin/brew' | path exists) {
    $env.HOMEBREW_PREFIX = '/opt/homebrew'
    $env.HOMEBREW_CELLAR = '/opt/homebrew/Cellar'
    $env.HOMEBREW_REPOSITORY = '/opt/homebrew'
}

# Personal and version-manager dirs, then Homebrew, then the system.
# Missing dirs are dropped and duplicates removed, keeping the first.
let asdf_data_dir = ($env.ASDF_DATA_DIR? | default ($nu.home-dir | path join '.asdf'))
$env.PATH = (
    [
        ($nu.home-dir | path join '.local/bin')
        ($nu.home-dir | path join 'bin')
        ($nu.home-dir | path join 'local/bin')
        ($asdf_data_dir | path join 'shims')
        ($nu.home-dir | path join 'go/bin')
        ($nu.home-dir | path join '.cargo/bin')
        /opt/homebrew/bin
        /opt/homebrew/sbin
        /usr/local/bin
        /usr/local/sbin
    ]
    | where { path exists }
    | append $env.PATH
    | append [/usr/bin /bin /usr/sbin /sbin]
    | uniq
)

#
# Editors
#

$env.EDITOR = if (which nvim | is-not-empty) { 'nvim' } else { 'vim' }
$env.VISUAL = $env.EDITOR
$env.config.buffer_editor = $env.EDITOR

#
# Shell behaviour
#

$env.config.show_banner = false
# zsh ends up in vi mode because $EDITOR contains "vi". Set to 'vi' to match.
$env.config.edit_mode = 'emacs'
$env.config.history.file_format = 'sqlite'
$env.config.history.max_size = 100_000
$env.config.history.isolation = false

# Nushell has no completions for external commands of its own. Ask fish, which
# already has them (including the docker/kubectl/starship completions that the
# fish config generates into its cache).
if (which fish | is-not-empty) {
    $env.config.completions.external = {
        enable: true
        max_results: 100
        completer: {|spans|
            let line = ($spans | str replace --all "'" "\\'" | str join ' ')
            # Not --no-config: that also empties fish_complete_path.
            ^fish --command $"set -p fish_complete_path $__fish_cache_dir/completions; complete '--do-complete=($line)'"
            | from tsv --flexible --noheaders --no-infer
            | rename value description
            | update value {|row|
                let value = $row.value
                let need_quote = ['\' ',' '[' ']' '(' ')' ' ' "\t" "'" '"' '`'] | any { $in in $value }
                if ($need_quote and ($value | path exists)) {
                    $'"($value | path expand --no-symlink | str replace --all '"' '\"')"'
                } else { $value }
            }
        }
    }
}

#
# Aliases
#

alias ll = ls -la
alias tailscale = ^/Applications/Tailscale.app/Contents/MacOS/Tailscale

#
# Tools
#

# asdf golang plugin: set GOROOT/GOPATH/GOBIN for the active Go version.
# The Go version only changes with the directory, so run it on cd (and once
# at the first prompt, when PWD goes from null to the start directory).
if ($asdf_data_dir | path join 'plugins/golang' | path exists) {
    $env.config.hooks.env_change.PWD = (
        $env.config.hooks.env_change.PWD? | default [] | append {|before, after|
            let go = (do --ignore-errors { ^asdf which go } | complete)
            if $go.exit_code == 0 and ($go.stdout | str trim | is-not-empty) {
                let goroot = ($go.stdout | str trim | path expand | path dirname | path dirname)
                $env.GOROOT = $goroot
                $env.GOPATH = ($goroot | path dirname | path join 'packages')
                $env.GOBIN = ($goroot | path dirname | path join 'bin')
            }
        }
    )
}

# Init scripts for starship and zoxide are generated into the vendor autoload
# dir, which Nushell sources after this file. Regenerated only when the
# tool's binary is newer than the script.
let autoload = ($nu.data-dir | path join 'vendor/autoload')
mkdir $autoload
for tool in [
    {name: starship, args: [init nu]}
    {name: zoxide, args: [init nushell]}
] {
    let bin = (which $tool.name | where type == external | get path.0?)
    let out = ($autoload | path join $'($tool.name).nu')
    if $bin == null {
        rm -f $out
        continue
    }
    if not ($out | path exists) or ((ls -l ($bin | path expand) | get modified.0) > (ls $out | get modified.0)) {
        run-external $bin ...$tool.args | save --force $out
    }
}
