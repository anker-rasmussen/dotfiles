#!/usr/bin/env bash
set -euo pipefail
dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
host="${HOSTNAME%%.*}"
sed "s/__HOSTNAME__/$host/g" "$dir/logo.txt.tmpl" > "$dir/logo.txt"
