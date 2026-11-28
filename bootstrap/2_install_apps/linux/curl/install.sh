#!/usr/bin/env bash
#
# install.sh - install what apt cannot: uv and Oh My Zsh.
# Run it AFTER ../apt/run.sh (zsh, git and curl come from apt).
# Changing the login shell to zsh is a setting, not an install: see chsh.sh.
#
# Usage:
#   bash install.sh
#
# Every step checks first and skips what is already done, so it is safe to re-run.
# Next step after this: setup (setup/conf dotfiles), then setup_linux.

set -u
source "$HOME/github/prosseek/bootstrap/bootstrap/_common/lib.sh"   # log, warn, run_step, finish

[ "$(uname -s)" = Linux ] || { echo "This script is for Linux." >&2; exit 1; }
[ "$(id -u)" -ne 0 ] || { echo "Do not run as root. Run as yourself (sudo is used when needed)." >&2; exit 1; }

# Programs this script needs. They are installed by ../apt/run.sh.
for cmd in curl git zsh; do
    command -v "$cmd" > /dev/null || { echo "$cmd not found. Run ../apt/run.sh first." >&2; exit 1; }
done

# fetch_and_run URL [ENV=VALUE ...]: download an install script to a temp file, then run it with sh.
# Not `curl ... | sh`: in a pipe a failed download looks like success (sh just runs nothing).
fetch_and_run() {
    local url="$1"; shift
    local tmp rc
    tmp="$(mktemp)" || return 1
    if ! curl -fsSL "$url" -o "$tmp"; then
        warn "download failed: $url"
        rm -f "$tmp"
        return 1
    fi
    env "$@" sh "$tmp"
    rc=$?
    rm -f "$tmp"
    return $rc
}

# 1. uv (Python). The installer puts it in ~/.local/bin.
#    UV_NO_MODIFY_PATH=1: do not touch shell profiles; setup/conf/zsh/zsh/path/path already has ~/.local/bin.
install_uv() {
    if command -v uv > /dev/null || [ -x "$HOME/.local/bin/uv" ]; then
        echo "    already installed: uv"
        return 2
    fi
    fetch_and_run https://astral.sh/uv/install.sh UV_NO_MODIFY_PATH=1 || return 1
    [ -x "$HOME/.local/bin/uv" ] || { warn "uv was not installed to ~/.local/bin"; return 1; }
}

# 2. Oh My Zsh. It lives in ~/.oh-my-zsh.
#    RUNZSH=no       do not start zsh when finished (this script keeps going)
#    CHSH=no         do not change the login shell here (chsh.sh does it)
#    KEEP_ZSHRC=yes  keep an existing ~/.zshrc (by default it is renamed and replaced)
install_ohmyzsh() {
    if [ -d "$HOME/.oh-my-zsh" ]; then
        echo "    already installed: ~/.oh-my-zsh"
        return 2
    fi
    fetch_and_run https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh \
        RUNZSH=no CHSH=no KEEP_ZSHRC=yes || return 1
    [ -d "$HOME/.oh-my-zsh" ] || { warn "~/.oh-my-zsh was not created"; return 1; }
}

main() {
    run_step uv      "uv (~/.local/bin/uv)"        install_uv
    run_step ohmyzsh "Oh My Zsh (~/.oh-my-zsh)"    install_ohmyzsh

    finish
}

main "$@"
