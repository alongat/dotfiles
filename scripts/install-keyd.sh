#!/bin/bash
set -e

repo_root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
source_config="$repo_root/keyd/default.conf"
destination="/etc/keyd/default.conf"
dry_run=false

if [ "${1:-}" = "--dry-run" ]; then
    dry_run=true
elif [ "$#" -gt 0 ]; then
    echo "Usage: $0 [--dry-run]"
    exit 1
fi

if ! command -v keyd >/dev/null 2>&1; then
    if $dry_run; then
        echo "  Would configure keyd after package installation"
        exit 0
    fi
    echo "  ❌ keyd is not installed"
    exit 1
fi

keyd check "$source_config"

if $dry_run; then
    if cmp -s "$source_config" "$destination" 2>/dev/null; then
        echo "  keyd configuration is current"
    else
        echo "  Would install: $destination"
    fi
    echo "  Would enable and start keyd.service"
    exit 0
fi

if cmp -s "$source_config" "$destination" 2>/dev/null; then
    echo "  keyd configuration is current"
else
    sudo install -Dm644 "$source_config" "$destination"
    echo "  Installed: $destination"
fi

sudo systemctl enable keyd.service
sudo systemctl restart keyd.service
echo "  ✅ Caps Lock configured as Hyper"
