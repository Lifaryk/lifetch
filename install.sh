#!/usr/bin/env bash
set -euo pipefail

inst_dir="$HOME/.local/bin"
target="$inst_dir/lifetch"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [[ "${1:-}" == "--uninstall" || "${1:-}" == "-u" ]]; then
    if [[ -f "$target" ]]; then
        rm -f "$target"
        printf 'Uninstalled lifetch from %s\n' "$target"
    else
        printf 'lifetch is not installed in %s\n' "$target"
    fi
    exit 0
fi

if [[ ! -f "$script_dir/lifetch" ]]; then
    printf 'Error: lifetch not found in %s\n' "$script_dir" >&2
    exit 1
fi

mkdir -p "$inst_dir"
install -m 755 "$script_dir/lifetch" "$target"
printf 'Installed lifetch to %s\n' "$target"

case ":$PATH:" in
    *":$inst_dir:"*) ;;
    *)
        printf '\nNote: %s is not in your PATH.\n' "$inst_dir"
        printf 'Add this to your ~/.bashrc or ~/.zshrc:\n'
        printf '  export PATH="$HOME/.local/bin:$PATH"\n'
        ;;
esac
