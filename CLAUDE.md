# Dotfiles: notes for Claude

Personal config, symlinked into `~/.config` and `~/.claude` by `dotfiles link`.

- `home/` — the same tree as the home folder: `home/.config/zsh` is linked to `~/.config/zsh`.
- New tool: add `home/.config/<tool>` and its line in `LINKS` of `bin/dotfiles`.
- `packages/` — the packages of dnf and brew, one name per line.
- `bin/` — the commands, on the `PATH`. They must run with bash 3.2: a new Mac has no other bash
  before the first `dotfiles update`.
- The scripts follow the [Google Shell Style Guide](https://google.github.io/styleguide/shellguide.html):
  one executable per file, no extension.
- Before a commit, `mise run check` must pass: shellcheck, shfmt, then the tests of `tests/`.
  `mise run format` formats the scripts. Add each new test file to the `check` task of `mise.toml`.
- Take the versions of the check tools from `mise.toml` only. After a version change, run
  `mise lock --platform linux-x64,macos-arm64`.
- With `errexit`, do not call a function on the left of `&&` or `||`, after `!`, or in an `if` or
  `while` condition: `errexit` is off in all its body there.
- Files are live via symlinks — edits apply immediately.
- `doc/` — the docs, listed in `doc/DOC.md`.
- `dotfiles update` changes the computer and uses `sudo`, and `docker_clean` is destructive: ask the
  user first. The tests use fake commands.
