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
$ stow nvim zsh claude
```

For `claude`, create the commands directory first so stow links only
`commands/personal` and leaves any org-managed commands alone:

```console
$ mkdir -p ~/.claude/commands && stow claude
```
