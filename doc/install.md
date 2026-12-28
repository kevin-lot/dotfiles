# Install

```bash
git clone https://github.com/kevin-lot/dotfiles.git ~/.dotfiles
~/.dotfiles/install.sh
```

The folder must be `~/.dotfiles`: the script and the links use this path.

`install.sh` links each configuration to its place in `~/.config` or `~/.claude`. It creates
`~/.zshrc` when there is none. When `~/.zshrc` exists without this line, the script asks you to add it:

```bash
source ~/.config/zsh/zshrc.main
```

The script does not replace a file or a folder that is not a link. It shows its path: move it, then
run the script again.

The script installs no tool. The zsh configuration ignores the tools that are not installed.

niri uses the keyboard layout `iook`. Install it with `linux/install.sh` of
[keyboard-mapping](https://github.com/kevin-lot/keyboard-mapping), before you start niri.
