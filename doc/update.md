# Update

`dotfiles update` installs what is missing and updates the rest, in this order:

| Step | What it does |
| --- | --- |
| repository | Pulls `~/.dotfiles`, only on `main` and with no change to commit. |
| packages | Fedora: `dnf` and `flatpak`. macOS: `brew`, then docker and colima. |
| links | The same as `dotfiles link`. |
| mise tools | Installs and updates the tools of `~/.config/mise/config.toml`. |
| cargo cache | Removes the sources of the crates that cargo can get back. |
| zsh plugins | Clones or updates the plugins in `~/.zsh_plugins`. |

A step that fails does not stop the next ones. The summary at the end shows the result of each step.

## Add a package

Add its name to a list of `packages/`: `common.txt`, `fedora.txt` or `macos.txt`. Then run
`dotfiles update`. When you remove a name, the package stays on the computer.

## Add a tool of mise

```bash
mise use --global <tool>
```

mise writes it in `home/.config/mise/config.toml` of the repository: commit it. For a tool of one
computer only, use a file in `~/.config/mise/conf.d/`, for example `~/.config/mise/conf.d/work.toml`.
