#!/usr/bin/env bash
#
# chsh.sh - make zsh the login shell. This is a setting, not an install, so it is not in install.sh.
# Run it after ../apt/run.sh (zsh comes from apt).
#
# Usage:
#   bash chsh.sh
#
# It takes effect at the next login (log out and in again; for SSH, reconnect).
# Safe to re-run: if the login shell is already zsh, it does nothing.

set -u
source "$HOME/github/prosseek/bootstrap/bootstrap/_common/lib.sh"   # log, warn, run_step, finish

[ "$(uname -s)" = Linux ] || { echo "This script is for Linux." >&2; exit 1; }
[ "$(id -u)" -ne 0 ] || { echo "Do not run as root. Run as yourself (sudo is used when needed)." >&2; exit 1; }
command -v zsh > /dev/null || { echo "zsh not found. Run ../apt/run.sh first." >&2; exit 1; }

# login_shell_zsh: sudo chsh does not ask for the password again (run.sh already ran sudo -v).
login_shell_zsh() {
    local zsh_path current
    zsh_path="$(command -v zsh)"
    current="$(getent passwd "$USER" | cut -d: -f7)"
    if [ "$current" = "$zsh_path" ]; then
        echo "    already zsh: $current"
        return 2
    fi
    sudo chsh -s "$zsh_path" "$USER" || return 1
    echo "    $current -> $zsh_path (log out and in to use it)"
}

main() {
    run_step chsh "login shell = zsh" login_shell_zsh

    finish
}

main "$@"
