#!/usr/bin/env bash
#
# 1_hostname.sh - the first step on a Linux machine (Raspberry Pi, macbuntu, macb): the host name.
# Run this first. The host name decides what kind of machine this is (see linux_type in _common/linux.sh):
#   rasp...      Raspberry Pi            (rasp5-2)
#   macbuntu...  Ubuntu on a MacBook     (notebook)
#   macb...      Ubuntu on a Mac server  (server)
#
#   1  Set host name (asks for the name; Enter skips it, then no password is asked)
#   2  Check that the host name is one of the three kinds above (linux_type is not "unknown")
#
# Run it as yourself, not with sudo.
#
# Usage:
#   bash 1_hostname.sh
#
# Safe to re-run.
set -u
# Shared helpers (log, warn, run_step, finish, linux_type ...) live in bootstrap/_common/lib.sh.
source "$HOME/github/prosseek/bootstrap/bootstrap/_common/lib.sh"

[ "$(uname -s)" = "Linux" ] || { echo "This script is for Linux." >&2; exit 1; }
[ "$(id -u)" -ne 0 ]        || { echo "Do not run as root. Run as yourself (sudo is used when needed)." >&2; exit 1; }

# ---------------------------------------------------------------------------
# 1. Set host name (asks the user; an empty answer skips it)
# ---------------------------------------------------------------------------
NAME=""

ask_hostname() {
    local current
    current="$(hostname -s)"
    # read fails when there is no terminal (e.g. piped input): treat it as "skip".
    read -r -p "Host name [now: $current] (Enter to skip): " NAME || NAME=""

    # A host name: letters, digits and "-", not starting or ending with "-", at most 63 characters.
    # This also keeps the name safe to use in the sed command below.
    if [ -n "$NAME" ] && ! [[ "$NAME" =~ ^[A-Za-z0-9]([A-Za-z0-9-]{0,61}[A-Za-z0-9])?$ ]]; then
        echo "'$NAME' is not a valid host name (letters, digits and '-' only): skipped." >&2
        NAME=""
    fi
}

step_1_hostname() {
    [ -n "$NAME" ] || { log "[1] No name given"; return 2; }
    log "[1] Host name: $NAME"

    # /etc/hostname and the running host name
    sudo hostnamectl set-hostname "$NAME" || { warn "[1] hostnamectl set-hostname"; return 1; }

    # Debian, Ubuntu and Raspberry Pi OS list the host name in /etc/hosts as 127.0.1.1.
    # Keep it in step with the new name, or sudo prints "unable to resolve host".
    if grep -q '^127\.0\.1\.1' /etc/hosts; then
        sudo sed -i "s/^127\.0\.1\.1.*/127.0.1.1\t$NAME/" /etc/hosts
    else
        printf '127.0.1.1\t%s\n' "$NAME" | sudo tee -a /etc/hosts > /dev/null
    fi

    # The NAME.local name on the local network (avahi), if it is running
    if systemctl is-active --quiet avahi-daemon; then
        sudo systemctl restart avahi-daemon
    fi

    local actual
    actual="$(hostnamectl --static)"
    echo "    host name: $actual"
    [ "$actual" = "$NAME" ] || warn "[1] host name is '$actual', expected '$NAME'"
}

# ---------------------------------------------------------------------------
# 2. Is it one of rasp..., macbuntu..., macb...?
# ---------------------------------------------------------------------------
step_2_type() {
    local type
    type="$(linux_type)"
    echo "    linux_type: $type  (host name: $(hostname -s))"
    [ "$type" != unknown ] || {
        warn "[2] host name '$(hostname -s)' does not start with rasp, macbuntu or macb: run this script again with a new name"
        return 1
    }
}

main() {
    # Ask everything first, so the rest can run unattended.
    ask_hostname
    # Ask for the password once, and only when there is a name to set.
    if [ -n "$NAME" ]; then
        sudo -v || { echo "sudo failed" >&2; exit 1; }
    fi

    run_step 1 "Set host name" step_1_hostname
    run_step 2 "Host name is rasp / macbuntu / macb" step_2_type

    finish "Next: install the apps (bootstrap/2_install_apps/linux/apt), then setup, then setup_linux"
}

main "$@"
