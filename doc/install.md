# Install

```bash
git clone https://github.com/kevin-lot/dotfiles.git ~/.dotfiles
~/.dotfiles/bin/dotfiles link
```

The folder must be `~/.dotfiles`: the command and the links use this path. In a new terminal,
`dotfiles link` is then enough, from any folder.

`home/` has the same tree as the home folder. `dotfiles link` links each configuration to the same
place: `~/.config/zsh` is a link to `~/.dotfiles/home/.config/zsh`. Run it again after a new
configuration comes in the repository. It creates `~/.zshrc` when there is none. When
`~/.zshrc` exists without this line, the command asks you to add it:

```bash
source ~/.config/zsh/zshrc.main
```

The command does not replace a file or a folder that is not a link. It shows its path: move it, then
run the command again.

The command installs no tool. The zsh configuration ignores the tools that are not installed.

niri uses the keyboard layout `iook`. Install it with `linux/install.sh` of
[keyboard-mapping](https://github.com/kevin-lot/keyboard-mapping), before you start niri.
