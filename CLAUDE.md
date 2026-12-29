# Dotfiles: notes for Claude

Personal config, symlinked into `~/.config` and `~/.claude` by `dotfiles link`.

- `home/` — the same tree as the home folder: `home/.config/zsh` is linked to `~/.config/zsh`.
- New tool: add `home/.config/<tool>` and its line in `LINKS` of `bin/dotfiles`.
- `packages/` — the packages of dnf and brew, one name per line.
- `bin/` — the commands, on the `PATH`. macOS runs them with bash 3.2.
- After a change of `bin/dotfiles`, run `tests/dotfiles_test`.
- Files are live via symlinks — edits apply immediately.
- `doc/` — the docs, listed in `doc/DOC.md`.
- `dotfiles update` changes the computer and uses `sudo`: ask the user first. The tests use fake commands.
