#!/usr/bin/env bash
# One-time setup. Run from the project root:  bash path/to/scripts/setup.sh [--allowlist]
#   default      : GUARD mode. opencode may run any command, but each one is checked first
#                  (hard denylist + Claude review). Fails closed.
#   --allowlist  : stricter. Only a fixed list of commands auto-runs; the rest asks you.
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
MODE="guard"; [ "${1:-}" = "--allowlist" ] && MODE="allowlist"

mkdir -p .agents .opencode/plugin
touch .agents/inbox_opencode.md .agents/inbox_claude.md .agents/decisions.md
[ -f .agents/models.txt ] || cp "$HERE/assets/models.example.txt" .agents/models.txt
[ -f AGENTS.md ] || cp "$HERE/assets/opencode_prompt.md" AGENTS.md

if [ -e opencode.json ]; then
  echo "opencode.json exists, not overwriting. Merge assets/opencode.$MODE.json by hand."
else
  cp "$HERE/assets/opencode.$MODE.json" opencode.json
  echo "Created opencode.json ($MODE mode)."
fi

if [ "$MODE" = "guard" ]; then
  cp "$HERE/assets/claude-guard.js" .opencode/plugin/claude-guard.js
  echo "Installed .opencode/plugin/claude-guard.js"
  command -v claude >/dev/null || echo "WARNING: 'claude' CLI not found. The guard will block every non-trivial command until it is installed."
fi

grep -qs '^.agents/state' .gitignore 2>/dev/null || printf '.agents/state/\n.agents/guard.log\n.env\nnode_modules/\n' >> .gitignore
[ -d .git ] || git init -q

[ -s .agents/inbox_opencode.md ] || printf '[FROM: claude] [TURN: 0] [TYPE: question]\nWhat app are we building? Propose a plan and file structure.\n' > .agents/inbox_opencode.md

echo "Done ($MODE mode). Next: edit .agents/models.txt, then run: bash $HERE/scripts/loop.sh 6"
