#!/usr/bin/env bash
# Bootstrap: install chezmoi (if missing) and apply these dotfiles.
# Usage from a clone:   ./install.sh
# Usage without clone:  see README.md
set -euo pipefail

DOTFILES="$(cd "$(dirname "$0")" && pwd)"

if ! command -v chezmoi >/dev/null; then
  if command -v brew >/dev/null; then
    brew install chezmoi
  else
    sh -c "$(curl -fsLS get.chezmoi.io)" -- -b "${HOME}/.local/bin"
    export PATH="${HOME}/.local/bin:${PATH}"
  fi
fi

chezmoi init --apply --source="${DOTFILES}"
