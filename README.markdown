# my [dot files](https://wiki.archlinux.org/index.php/Dotfiles)
------------------------------

Install stow:

```console
# on mac
$ brew install stow

# on linux
$ sudo apt install stow
```

Then install the dotfiles you want:

```console
$ stow nvim zsh claude rex
```

`.stowrc` turns off folding, so stow links individual files rather than
whole directories like `~/.config`. Otherwise apps that write to a linked
directory write into this repo.

For `claude`, create the commands directory first so stow links only
`commands/personal` and leaves any org-managed commands alone:

```console
$ mkdir -p ~/.claude/commands && stow claude
```

For `git`, create `~/.gitconfig` as a local file that includes the shared
config, so `git config --global` writes stay out of this repo:

```console
$ printf '[include]\n\tpath = ~/.gitconfig.shared\n' > ~/.gitconfig && stow git
```

For `rex`, put machine-specific config in `~/.config/rex/local.lua`, which
isn't tracked. It can bind keys and define actions, and return a table that
overrides the settings at the top of `init.lua`:

```lua
return {
  project_dir = os.getenv("HOME") .. "/src/my-project",
}
```
