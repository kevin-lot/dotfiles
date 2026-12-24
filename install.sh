#!/usr/bin/env bash

#set -o xtrace -o errexit
set -o errexit

OS=$(uname -s | tr '[:upper:]' '[:lower:]')
if [[ "${OS}" == "linux" ]]; then
    OS=$(uname -n | tr '[:upper:]' '[:lower:]')
fi

ln -sf ~/.dotfiles/config/btop ~/.config/.
# Short options: macOS has no long ones.
mkdir -p ~/.claude/skills
ln -sfn ~/.dotfiles/config/claude/skills/k-concept-refactor ~/.claude/skills/k-concept-refactor
ln -sfn ~/.dotfiles/config/claude/skills/k-loop-review ~/.claude/skills/k-loop-review
ln -sfn ~/.dotfiles/config/claude/skills/k-security-audit ~/.claude/skills/k-security-audit
ln -sf ~/.dotfiles/config/claude/statusline.sh ~/.claude/statusline.sh
mkdir -p ~/.claude/output-styles
ln -sfn ~/.dotfiles/config/claude/output-styles/k-direct.md ~/.claude/output-styles/k-direct.md
ln -sf ~/.dotfiles/config/fontconfig ~/.config/.
ln -sf ~/.dotfiles/config/git ~/.config/.
ln -sf ~/.dotfiles/config/lazygit ~/.config/.
ln -sf ~/.dotfiles/config/lsd ~/.config/.
ln -sf ~/.dotfiles/config/micro ~/.config/.
ln -sf ~/.dotfiles/config/niri ~/.config/.
ln -sf ~/.dotfiles/config/noctalia ~/.config/.
ln -sf ~/.dotfiles/config/terminator ~/.config/.
ln -sf ~/.dotfiles/config/zsh ~/.config/.
ln -sf ~/.dotfiles/config/starship.toml ~/.config/.
