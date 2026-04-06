#!/bin/bash
# Cross-platform Python launcher for llm-wiki scripts

set -euo pipefail

if [ "$#" -lt 1 ]; then
  echo "Usage: bash run-python.sh <script.py> [args...]" >&2
  exit 1
fi

if command -v python3 >/dev/null 2>&1; then
  exec python3 "$@"
fi

if command -v python >/dev/null 2>&1; then
  exec python "$@"
fi

if command -v py >/dev/null 2>&1; then
  exec py -3 "$@"
fi

echo "No Python runtime found. Install Python 3.11+ and ensure python3/python/py is available in PATH." >&2
exit 1
