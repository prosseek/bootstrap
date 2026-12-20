#!/usr/bin/env bash
#
# bootstrap.sh - clone the private prosseek/setup repo on a brand-new machine.
#
# Usage:
#   bash bootstrap.sh                          # asks for the token (hidden input)
#   GH_TOKEN=ghp_xxxxxxxx bash bootstrap.sh   # no question (headless machines)
#
# GH_TOKEN: prosseek's GitHub token with the "admin:public_key" scope.
# It is only used once, to register this machine's SSH key on GitHub.
# Revoke it afterwards: https://github.com/settings/tokens
#
# Notes:
#   - Safe to re-run: an existing key is reused, and nothing is asked
#     if GitHub already accepts the key.
#   - Old keys on GitHub are never deleted by this script. If a machine was
#     reformatted, remove its old key by hand: https://github.com/settings/keys
#   - Do NOT delete ~/.ssh to retry. It would also remove authorized_keys (SSH
#     login to a server), the other accounts' keys and ~/.ssh/config.
#     To force a new key, remove only this one: rm ~/.ssh/id_ed25519_prosseek*
#   - The user's git config is ignored (GIT_CONFIG_GLOBAL below), so url.insteadOf
#     rules such as git@github.com:prosseek/ -> git@prosseek: (an ssh host alias
#     that may not exist yet) cannot break the clone.
#   - To test the fresh-machine condition on a used machine:
#       mv ~/.config/git ~/.config/git.bak   # restore it afterwards
set -euo pipefail

ACCOUNT="prosseek"
KEY="$HOME/.ssh/id_ed25519_$ACCOUNT"
REPO_URL="git@github.com:$ACCOUNT/setup.git"
TARGET="$HOME/github/$ACCOUNT/setup"
API="https://api.github.com/user/keys"
TOKEN_URL="https://github.com/settings/tokens/new?scopes=admin:public_key&description=bootstrap"

SSH_CMD="ssh -i $KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new"
export GIT_SSH_COMMAND="$SSH_CMD"
# Ignore the user's/system git config (e.g. url.insteadOf rewrites to an ssh host alias
# like "prosseek") so bootstrap always talks to github.com with its own key.
export GIT_CONFIG_GLOBAL=/dev/null
export GIT_CONFIG_NOSYSTEM=1

TOKEN_USED=0

log() { echo "==> $*"; }
die() { echo "ERROR: $*" >&2; exit 1; }

# The key title on GitHub is the hostname. Several machines may share a name
# (e.g. "raspberrypi"); that is fine, because this script never deletes keys.
machine_name() {
    local n="${MACHINE_NAME:-$(uname -n | cut -d. -f1)}"
    [ -n "$n" ] && [ "$n" != "localhost" ] || die "Set MACHINE_NAME=<name>"
    echo "$n"
}

require_token() {
    [ -n "${GH_TOKEN:-}" ] && return
    # No GH_TOKEN given: ask for it (hidden input). /dev/tty also works when this script
    # is started as "bash <(curl ...)" or "curl ... | bash".
    if [ -r /dev/tty ]; then
        echo "A token is needed once, to register this machine's SSH key."
        echo "  Create it (scope: admin:public_key): $TOKEN_URL"
        printf 'Paste the token (input is hidden): ' > /dev/tty
        read -rs GH_TOKEN < /dev/tty
        printf '\n' > /dev/tty
        export GH_TOKEN
    fi
    [ -n "${GH_TOKEN:-}" ] || die "GH_TOKEN is empty.
  1. Create a token (scope: admin:public_key): $TOKEN_URL
  2. Run: GH_TOKEN=ghp_xxxxxxxx bash bootstrap.sh"
}

can_access_repo() {
    command -v git > /dev/null || die "git is not installed."
    git ls-remote "$REPO_URL" > /dev/null 2> "${TMPDIR:-/tmp}/bootstrap_ls_remote.err"
}

ensure_key() {
    mkdir -p "$HOME/.ssh"
    chmod 700 "$HOME/.ssh"
    if [ -f "$KEY" ]; then
        log "SSH key exists: $KEY"
        return
    fi
    log "Creating SSH key: $KEY"
    ssh-keygen -q -t ed25519 -N "" -C "$(machine_name)" -f "$KEY"
}

register_key() {
    local name resp code
    name="$(machine_name)"
    log "Registering key on GitHub as '$name'"
    resp="$(curl -sS -w '\n%{http_code}' -X POST "$API" \
        -H "Authorization: Bearer $GH_TOKEN" \
        -H "Accept: application/vnd.github+json" \
        -d "{\"title\":\"$name\",\"key\":\"$(cat "$KEY.pub")\"}")"
    code="${resp##*$'\n'}"
    if [ "$code" != "201" ]; then
        echo "${resp%$'\n'*}" >&2
        die "Key registration failed (HTTP $code). If 'key is already in use': the key is on another GitHub account or is a repo deploy key. Remove it there (https://github.com/settings/keys), or delete $KEY* and run again to create a new key."
    fi
    TOKEN_USED=1
}

ensure_github_access() {
    if can_access_repo; then
        log "GitHub already accepts this key"
        return
    fi
    require_token
    register_key
    # A newly registered key can take a few seconds to become active on GitHub
    local i
    for i in 1 2 3; do
        sleep 3
        can_access_repo && return
        log "Waiting for GitHub to activate the key ($i/3)"
    done
    cat "${TMPDIR:-/tmp}/bootstrap_ls_remote.err" >&2 || true
    die "Still cannot access $REPO_URL. Check: $SSH_CMD -T git@github.com"
}

clone_setup() {
    mkdir -p "$(dirname "$TARGET")"
    if [ -d "$TARGET/.git" ]; then
        log "Updating $TARGET"
        git -C "$TARGET" pull
    else
        log "Cloning $REPO_URL"
        git clone "$REPO_URL" "$TARGET"
    fi
    # Pin this key to the repo so later pull/push work without any token
    git -C "$TARGET" config core.sshCommand "$SSH_CMD"
}

main() {
    ensure_key
    ensure_github_access
    clone_setup
    log "Done: $TARGET"
    if [ "$TOKEN_USED" = 1 ]; then
        log "Revoke the token now: https://github.com/settings/tokens"
    fi
}

main "$@"
