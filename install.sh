#!/usr/bin/env bash

set -o errexit -o nounset

exit_code=0

link() {
    local source="${HOME}/.dotfiles/config/$1"
    local target="${HOME}/$2"

    if [[ ! -e "${source}" ]]; then
        echo "not linked: ${source} does not exist." >&2
        exit_code=1
        return
    fi
    if [[ -e "${target}" && ! -L "${target}" ]]; then
        echo "not linked: ${target} is not a link. Move it, then run this script again." >&2
        exit_code=1
        return
    fi

    mkdir -p "$(dirname "${target}")"
    # Short options: macOS has no long ones.
    ln -sfn "${source}" "${target}"
}

link btop .config/btop
link claude/output-styles/k-direct.md .claude/output-styles/k-direct.md
link claude/skills/k-concept-refactor .claude/skills/k-concept-refactor
link claude/skills/k-loop-review .claude/skills/k-loop-review
link claude/skills/k-security-audit .claude/skills/k-security-audit
link claude/statusline.sh .claude/statusline.sh
link fontconfig .config/fontconfig
link git .config/git
link lazygit .config/lazygit
link lsd .config/lsd
link micro .config/micro
link niri .config/niri
link noctalia .config/noctalia
link starship.toml .config/starship.toml
link terminator .config/terminator
link zsh .config/zsh

# A plain file, not a link: some installers add their own lines to it.
zshrc_line='source ~/.config/zsh/zshrc.main'
if [[ ! -e "${HOME}/.zshrc" && ! -L "${HOME}/.zshrc" ]]; then
    echo "${zshrc_line}" > "${HOME}/.zshrc"
elif ! grep -qs '^[^#]*zsh/zshrc\.main' "${HOME}/.zshrc"; then
    echo "not loaded: ${HOME}/.zshrc does not load the zsh configuration. It must have this line: ${zshrc_line}" >&2
    exit_code=1
fi

exit "${exit_code}"
