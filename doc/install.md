# Install

On macOS, install [Homebrew](https://brew.sh) first. Then, on Fedora or macOS:

```bash
git clone https://github.com/kevin-lot/dotfiles.git ~/.dotfiles
~/.dotfiles/bin/dotfiles update
```

On a new Fedora, make zsh your shell, then log out and log in:

```bash
chsh -s /usr/bin/zsh
```

The folder must be `~/.dotfiles`: the command and the links use this path. In a new terminal,
`dotfiles update` is then enough, from any folder. Run it again to update the computer:
[update.md](update.md) tells what it does.

## Links

`home/` has the same tree as the home folder. `dotfiles link` links each configuration to the same
place: `~/.config/zsh` is a link to `~/.dotfiles/home/.config/zsh`. `dotfiles update` does it too.
Use `dotfiles link` to make only the links, for example after you add a configuration.

The command creates `~/.zshrc` when there is none. When `~/.zshrc` exists without this line, the
command asks you to add it:

```bash
source ~/.config/zsh/zshrc.main
```

The command does not replace a file or a folder that is not a link. It shows its path: move it, then
run the command again.

## Keyboard

niri uses the keyboard layout `iook`. Install it with `linux/install.sh` of
[keyboard-mapping](https://github.com/kevin-lot/keyboard-mapping), before you start niri.
