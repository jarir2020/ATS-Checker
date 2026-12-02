#!/usr/bin/env bash
# ATS Checker — start local server

set -e

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
cd "$DIR"

PORT="${PORT:-8000}"
HOST="${HOST:-127.0.0.1}"

if [ -z "${PHP_BIN:-}" ]; then
    if [ -x "$HOME/.local/bin/php" ]; then
        PHP_BIN="$HOME/.local/bin/php"
    else
        PHP_BIN="php"
    fi
fi

if ! command -v "$PHP_BIN" >/dev/null 2>&1; then
    echo "PHP CLI executable not found: $PHP_BIN" >&2
    exit 1
fi

if ! "$PHP_BIN" -r 'exit(PHP_VERSION_ID >= 70400 ? 0 : 1);'; then
    echo "ATS Checker requires PHP 7.4 or newer." >&2
    exit 1
fi

TARGET_URL="http://$HOST:$PORT"
if [ -f .env ]; then
    if grep -q '^APP_URL=' .env; then
        CURRENT_URL="$(grep -m1 '^APP_URL=' .env | cut -d= -f2-)"
        if [ "$CURRENT_URL" != "$TARGET_URL" ]; then
            sed -i "s|^APP_URL=.*|APP_URL=$TARGET_URL|" .env
        fi
    else
        echo "APP_URL=$TARGET_URL" >> .env
    fi
fi

echo "ATS Checker — $TARGET_URL"
exec "$PHP_BIN" -d upload_max_filesize=12M -d post_max_size=16M -S "$HOST:$PORT" -t "$DIR"
