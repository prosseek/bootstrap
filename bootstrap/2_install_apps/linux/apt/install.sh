#!/usr/bin/env bash
#
# install.sh - install apt packages, one category at a time (the Linux twin of ../../mac/brew/install.sh).
# A category is one file in aptfile/: aptfile/<category>.apt (e.g. essential.apt).
#
# Usage:
#   bash install.sh              # no argument: only essential.apt
#   bash install.sh essential    # the same, written out
#   bash install.sh all          # every aptfile/*.apt
#
# For every line it prints skip / installed / FAIL.
# Safe to re-run: what is installed is skipped.
# To add a category: create aptfile/<name>.apt. This script does not change.
#
# Uses only bash and apt: it runs on a fresh machine, before zsh and the dotfiles exist.

set -u
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$HOME/github/prosseek/bootstrap/bootstrap/_common/lib.sh"   # log, warn, run_step, run_categories_ext, finish

command -v apt-get > /dev/null || { echo "apt-get not found: this is not a Debian/Ubuntu machine." >&2; exit 1; }
[ "$(id -u)" -ne 0 ] || { echo "Do not run as root. Run as yourself (sudo is used when needed)." >&2; exit 1; }

# is_installed PACKAGE: dpkg says "install ok installed"
is_installed() {
    dpkg -s "$1" 2> /dev/null | grep -q '^Status: install ok installed'
}

# install_category: go through "$CURRENT.apt" one line at a time.
install_category() {
    local file="$DIR/aptfile/$CURRENT.apt"
    [ -f "$file" ] || { warn "[$CURRENT] no such file: $CURRENT.apt"; return 1; }

    log "[$CURRENT] $CURRENT.apt"

    local line pkg installed=0 skipped=0 failed=0

    while IFS= read -r line || [ -n "$line" ]; do
        line="${line%%#*}"                 # remove a comment
        read -r pkg _ <<< "$line"          # first word = package name
        [ -n "$pkg" ] || continue          # blank line

        if is_installed "$pkg"; then
            echo "    skip       $pkg"
            skipped=$((skipped + 1))
        elif sudo apt-get install -y "$pkg"; then
            echo "    installed  $pkg"
            installed=$((installed + 1))
        else
            warn "[$CURRENT] FAIL: $pkg"
            failed=$((failed + 1))
        fi
    done < "$file"

    echo "    -> $installed installed, $skipped skipped, $failed failed"
}

# link_fd: Debian/Ubuntu install fd as "fdfind" (the name "fd" is taken by another package).
# Link it to ~/.local/bin/fd so that `fd` works (Mac: brew installs it as "fd").
link_fd() {
    command -v fdfind > /dev/null || { warn "fdfind not found (fd-find is not installed)"; return 1; }
    mkdir -p "$HOME/.local/bin"
    ln -sf "$(command -v fdfind)" "$HOME/.local/bin/fd"
    echo "    ~/.local/bin/fd -> $(command -v fdfind)"
}

main() {
    [ "$#" -le 1 ] || { echo "Usage: bash install.sh [CATEGORY | all]   (no argument = essential)" >&2; exit 1; }

    sudo apt-get update || warn "apt-get update failed"

    local category="${1:-essential}"
    if [ "$category" = all ]; then
        run_categories_ext "$DIR/aptfile" apt install_category
    else
        run_categories_ext "$DIR/aptfile" apt install_category "$category"
    fi

    run_step fd "fd link (~/.local/bin/fd)" link_fd

    finish
}

main "$@"
