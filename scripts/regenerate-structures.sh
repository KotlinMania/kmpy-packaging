#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "$0")/.." && pwd)
exec "$root/scripts/regenerate-python.sh" --module packaging/_structures.py "$@"
