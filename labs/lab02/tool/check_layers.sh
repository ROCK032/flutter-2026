#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
violations=$(grep -rl 'package:http' lib || test "$?" -eq 1)
if [[ -n "$violations" ]]; then
  violations=$(printf '%s\n' "$violations" | grep -vE '^lib/core/api/|_repository\.dart$' || test "$?" -eq 1)
fi
if [[ -n "$violations" ]]; then
  printf '%s\n' "$violations"
  exit 1
fi
