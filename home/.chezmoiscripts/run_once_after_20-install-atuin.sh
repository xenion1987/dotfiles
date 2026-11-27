#!/usr/bin/env bash
# atuin is installed via its own installer (into ~/.atuin) on all machines.
set -euo pipefail

if command -v atuin >/dev/null || [[ -x "${HOME}/.atuin/bin/atuin" ]]; then
  exit 0
fi

curl --proto '=https' --tlsv1.2 -LsSf https://setup.atuin.sh | sh
