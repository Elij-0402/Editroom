#!/bin/zsh
# Preserve the familiar build entry point without upstream credentials or publishing.
set -euo pipefail
PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
exec bash "$PROJECT_DIR/scripts/build-relay.sh"
