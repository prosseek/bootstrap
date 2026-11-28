# mac.sh - macOS-only helpers: require_mac_user, set_default, Homebrew, computer_name, System Settings panes.
# Loaded by lib.sh on macOS only (needs core.sh). Do not run it, and do not source it directly: source lib.sh.
# Also used by the Mac settings scripts in setup_mac:
#   _Mac/auto_setup/1_run.sh, 2_sudorun.sh, and _ManualSetup/_mac_manual_setup/manual_setup.sh

require_mac_user() {
    [ "$(uname -s)" = "Darwin" ] || { echo "This script is for macOS." >&2; exit 1; }
    [ "$(id -u)" -ne 0 ]        || { echo "Do not run as root (brew refuses). Run as yourself." >&2; exit 1; }
}

# set_default DOMAIN KEY -TYPE VALUE
# defaults write, then read it back and compare. A mismatch is a failure.
set_default() {
    local domain="$1" key="$2" type="$3" value="$4" expected actual
    defaults write "$domain" "$key" "$type" "$value" || { warn "defaults write $domain $key"; return 1; }
    case "$type" in
        -bool) [ "$value" = true ] && expected=1 || expected=0 ;;
        *)     expected="$value" ;;
    esac
    actual="$(defaults read "$domain" "$key" 2>/dev/null)"
    if [ "$actual" = "$expected" ]; then
        echo "    ok  $domain $key = $actual"
    else
        warn "$domain $key: expected '$expected', got '${actual:-(unset)}'"
    fi
}

# Put brew on PATH for this script (Apple Silicon, then Intel). Returns 1 if brew is not installed.
load_brew() {
    local b
    for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
        [ -x "$b" ] && { eval "$("$b" shellenv)"; return 0; }
    done
    return 1
}

# Install Homebrew when it is missing, and put brew on PATH for this script.
# Safe to re-run: does nothing when brew is already installed.
# `brew` itself needs no sudo, but its installer creates /opt/homebrew as an administrator.
# The password is asked here (sudo -v), so NONINTERACTIVE=1 can run the installer without more questions.
# PATH for later shells comes from setup's zprofile (it has /opt/homebrew/bin).
ensure_brew() {
    load_brew && return 0
    log "Homebrew is not installed: installing it"
    sudo -v || { warn "Homebrew installer needs the administrator password (sudo failed)"; return 1; }
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" \
        || { warn "Homebrew install failed"; return 1; }
    load_brew || { warn "Homebrew installed, but brew was not found afterwards"; return 1; }
}

# computer_name [GIVEN]: the computer name used in file names (installed.<computer>.txt).
#   GIVEN if one was passed, otherwise LocalHostName, otherwise `hostname -s`.
#   Lower-cased; anything but letters, digits, "-" and "_" becomes "-" (safe in a file name).
computer_name() {
    local name="${1:-}"
    [ -n "$name" ] || name="$(scutil --get LocalHostName 2>/dev/null)"
    [ -n "$name" ] || name="$(hostname -s)"
    printf '%s' "$name" | tr '[:upper:]' '[:lower:]' | sed -E 's/[^a-z0-9_-]+/-/g; s/^-+|-+$//g'
}

# --- System Settings panes: open several panes in a row, so the back button (<-) walks through them ---
# Used by setup_mac/_ManualSetup/_mac_manual_setup/manual_setup.sh.
# A step calls queue_pane (once per pane) and add_manual (its instruction); main calls open_panes
# after the last step and before finish.

PANE_DELAY=0.5   # seconds between two `open` calls
PANES=()         # URLs to open, in step order (see open_panes)
PANE_STEPS=()    # PANE_STEPS[i] = the step number that PANES[i] belongs to

# queue_pane STEP URL: remember a pane (open_panes opens them all at the end)
# and show the command that opens it.
queue_pane() {
    PANE_STEPS+=("$1")
    PANES+=("$2")
    echo "    open \"$2\""
}

# add_manual STEP TEXT: add the instruction to the final list, followed by the
# open command of every pane queued for this step (none for steps without a pane).
add_manual() {
    local step="$1" text="$2" entry i
    entry="$step  $text"
    for i in ${PANES[@]+"${!PANES[@]}"}; do
        [ "${PANE_STEPS[$i]}" = "$step" ] && entry+=$'\n'"      open \"${PANES[$i]}\""
    done
    MANUAL+=("$entry")
}

# open_panes: open every queued pane, PANE_DELAY seconds apart, and print each command.
# Reverse order: the first queued pane is opened last, so it stays on screen and the
# back button (<-) goes to the next one.
open_panes() {
    local i n="${#PANES[@]}"
    [ "$n" -gt 0 ] || return 0

    # `open` calls that arrive while System Settings is still starting may be lost, so start it first.
    if ! pgrep -x "System Settings" > /dev/null 2>&1; then
        open -a "System Settings" > /dev/null 2>&1 || true
        sleep 2
    fi

    log "Opening $n System Settings panes, ${PANE_DELAY}s apart (use the back button <- to go on)"
    for (( i = n - 1; i >= 0; i-- )); do
        echo "    [${PANE_STEPS[$i]}] open \"${PANES[$i]}\""
        open "${PANES[$i]}" > /dev/null 2>&1 || warn "could not open ${PANES[$i]}"
        sleep "$PANE_DELAY"
    done
}
