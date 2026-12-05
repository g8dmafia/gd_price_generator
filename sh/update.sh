#!/bin/bash
set -euo pipefail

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

exec 9>"$CONTROL_DIR/generate.lock"
flock 9

./sh/make_db_backup.sh
$COMPOSE run --rm generator
./sh/upd_main_price.sh
./sh/upd_opt_price.sh
./sh/get_sitemap.sh
./sh/warm_up_cache.sh
