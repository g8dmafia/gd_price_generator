#!/bin/bash
set -euo pipefail

echo "generate price"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

echo "$APP_DIR"
/bin/ls -lah "$APP_DIR"

cd "$SCRIPT_DIR"
./remove_old_files.sh

echo "--//--"

PYTHONIOENCODING=utf8 "$APP_DIR/.venv/bin/python" "$APP_DIR/app/app.py"

echo "--//--"

echo "generate price end"
