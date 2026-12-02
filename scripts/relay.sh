#!/usr/bin/env bash
# Start the relay from the PROJECT ROOT:  bash path/to/scripts/relay.sh
set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
[ -d .agents ] || { echo "Run setup.sh first (no .agents/ here)."; exit 1; }
command -v node >/dev/null || { echo "Node.js is required."; exit 1; }
exec node "$HERE/relay_server.mjs"
