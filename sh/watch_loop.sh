#!/bin/bash
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"

. "$SCRIPT_DIR/compose.sh"

cd "$REPO_DIR"

if [ -f .env ]; then
  set -a
  # shellcheck disable=SC1091
  . ./.env
  set +a
fi

CONTROL_DIR="${CONTROL_DIR:-$REPO_DIR/../../data/price/control}"
mkdir -p "$CONTROL_DIR"

while true; do
  if [ -f "$CONTROL_DIR/run.request" ]; then
    exec 9>"$CONTROL_DIR/generate.lock"
    if flock -n 9; then
      rm -f "$CONTROL_DIR/run.request" "$CONTROL_DIR/run.done"
      echo "=== $(date -Is) start ===" >> "$CONTROL_DIR/generate.log"
      status=0
      $COMPOSE run --rm generator >> "$CONTROL_DIR/generate.log" 2>&1 || status=$?
      echo "=== $(date -Is) done status=$status ===" >> "$CONTROL_DIR/generate.log"
      printf "%s\n" "$status" > "$CONTROL_DIR/run.done"
      flock -u 9
    fi
    exec 9>&-
  fi
  sleep 5
done
