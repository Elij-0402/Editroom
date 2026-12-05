#!/bin/bash
# Rebuild only the source pinned in Vendor/ffmpeg/source.json.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
exec python3 "$ROOT/scripts/build-ffmpeg.py" "$@"
