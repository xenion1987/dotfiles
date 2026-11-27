#!/usr/bin/env bash
# Installs the atuin binary into ~/.atuin/bin on all machines.
#
# Uses the release installer directly instead of https://setup.atuin.sh:
# the latter runs `atuin setup`, which appends `eval "$(atuin init zsh)"` to
# ~/.zshrc. ATUIN_NO_MODIFY_PATH=1 keeps the installer itself from editing
# .zshrc/.zshenv/.profile/.bashrc. PATH and shell integration are handled by
# the managed ~/.zshrc. Run `atuin login` / `atuin import auto` manually.
set -euo pipefail

if command -v atuin >/dev/null || [[ -x "${HOME}/.atuin/bin/atuin" ]]; then
  exit 0
fi

curl --proto '=https' --tlsv1.2 -LsSf \
  https://github.com/atuinsh/atuin/releases/latest/download/atuin-installer.sh |
  ATUIN_NO_MODIFY_PATH=1 sh
