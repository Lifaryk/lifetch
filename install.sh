#!/usr/bin/env bash
set -euo pipefail

user_local_bin="$HOME/.local/bin"
user_target="$user_local_bin/lifetch"
sys_bin_dir="/usr/local/bin"
sys_target="$sys_bin_dir/lifetch"
script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

path_line='export PATH="$HOME/.local/bin:$PATH"'
marker_start='# >>> lifetch path >>>'
marker_end='# <<< lifetch path <<<'

add_path_to_rc() {
    local rc_file="$1"
    [[ -f "$rc_file" ]] || return 0
    grep -Fq "$marker_start" "$rc_file" && return 0

    {
        printf '\n%s\n' "$marker_start"
        printf '%s\n' "$path_line"
        printf '%s\n' "$marker_end"
    } >> "$rc_file"
    printf 'Added %s to %s\n' "$user_local_bin" "$rc_file"
}

remove_path_from_rc() {
    local rc_file="$1"
    [[ -f "$rc_file" ]] || return 0
    grep -Fq "$marker_start" "$rc_file" || return 0

    local tmp_file
    tmp_file="$(mktemp)"
    awk -v s="$marker_start" -v e="$marker_end" '
        $0 == s { skip = 1; next }
        $0 == e { skip = 0; next }
        !skip { print }
    ' "$rc_file" > "$tmp_file"
    mv "$tmp_file" "$rc_file"
    printf 'Removed PATH entry from %s\n' "$rc_file"
}

if [[ "${1:-}" == "--uninstall" || "${1:-}" == "-u" ]]; then
    removed=0
    if [[ -f "$user_target" ]]; then
        rm -f "$user_target"
        printf 'Uninstalled lifetch from %s\n' "$user_target"
        removed=1
    fi
    if [[ -f "$sys_target" ]]; then
        if [[ -w "$sys_bin_dir" ]]; then
            rm -f "$sys_target"
        elif command -v sudo >/dev/null 2>&1; then
            sudo rm -f "$sys_target"
        else
            printf 'Warning: cannot remove %s without sudo\n' "$sys_target" >&2
        fi
        printf 'Uninstalled lifetch from %s\n' "$sys_target"
        removed=1
    fi
    remove_path_from_rc "$HOME/.bashrc"
    remove_path_from_rc "$HOME/.zshrc"
    if [[ "$removed" -eq 0 ]]; then
        printf 'lifetch is not installed\n'
    fi
    exit 0
fi

if [[ ! -f "$script_dir/lifetch" ]]; then
    printf 'Error: lifetch not found in %s\n' "$script_dir" >&2
    exit 1
fi

if [[ "${1:-}" != "--user" ]]; then
    if [[ -w "$sys_bin_dir" ]]; then
        install -m 755 "$script_dir/lifetch" "$sys_target"
        printf 'Installed lifetch to %s\n' "$sys_target"
        exit 0
    elif command -v sudo >/dev/null 2>&1; then
        if sudo install -m 755 "$script_dir/lifetch" "$sys_target"; then
            printf 'Installed lifetch to %s\n' "$sys_target"
            exit 0
        fi
    fi
fi

mkdir -p "$user_local_bin"
install -m 755 "$script_dir/lifetch" "$user_target"
printf 'Installed lifetch to %s\n' "$user_target"

add_path_to_rc "$HOME/.bashrc"
add_path_to_rc "$HOME/.zshrc"

case ":$PATH:" in
    *":$user_local_bin:"*) ;;
    *)
        printf '\nRestart your terminal or run:\n'
        printf '  source ~/.bashrc   # or ~/.zshrc\n'
        ;;
esac
