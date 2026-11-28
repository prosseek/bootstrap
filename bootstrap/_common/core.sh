# core.sh - the helpers every script needs, on any OS: log, warn, run_step, manual, check, finish.
# Loaded by lib.sh. Do not run it, and do not source it directly: source lib.sh.
#
# Each step prints its result right after it runs, and finish() prints a summary table:
#   OK       done (a `defaults write` is read back and compared)
#   FAIL     something went wrong; the reason is listed under "Failed steps"
#   SKIP     intentionally not run (e.g. no computer name given)
#   No Auto  cannot be automated; do it by hand as written in readme.md
#
# Do not use `set -e` in the scripts: one failed step must not stop the others.

FAILED=()    # reasons of failures
MANUAL=()    # [No Auto] instructions
RESULTS=()   # "STATUS|number|label", for the summary table

if [ -t 1 ]; then
    C_OK=$'\033[32m'; C_FAIL=$'\033[31m'; C_WARN=$'\033[33m'; C_OFF=$'\033[0m'
else
    C_OK=''; C_FAIL=''; C_WARN=''; C_OFF=''
fi

log()  { echo "==> $*"; }
warn() { echo "${C_FAIL}!!  $*${C_OFF}" >&2; FAILED+=("$*"); }

paint() {   # paint STATUS -> colored status text, padded to 7 characters
    case "$1" in
        OK)   printf '%s%-7s%s' "$C_OK"   "$1" "$C_OFF" ;;
        FAIL) printf '%s%-7s%s' "$C_FAIL" "$1" "$C_OFF" ;;
        *)    printf '%s%-7s%s' "$C_WARN" "$1" "$C_OFF" ;;
    esac
}

# run_step NUMBER LABEL FUNCTION
# The function returns 2 to say SKIP, or 3 to say [No Auto] (it adds its own line to MANUAL first).
# A warn() inside it, or any other non-zero return, is FAIL.
run_step() {
    local num="$1" label="$2" fn="$3" before="${#FAILED[@]}" rc status
    "$fn"; rc=$?
    if   [ "$rc" -eq 2 ]; then status="SKIP"
    elif [ "$rc" -eq 3 ]; then status="No Auto"
    elif [ "$rc" -ne 0 ] || [ "${#FAILED[@]}" -gt "$before" ]; then status="FAIL"
    else status="OK"
    fi
    [ "$status" = FAIL ] && [ "${#FAILED[@]}" -eq "$before" ] && FAILED+=("[$num] $label: returned $rc")
    RESULTS+=("$status|$num|$label")
    echo "    -> [$num] $(paint "$status") $label"
}

# manual NUMBER LABEL INSTRUCTION: a [No Auto] step; the instruction is printed at the end.
manual() {
    RESULTS+=("No Auto|$1|$2")
    MANUAL+=("$1  $3")
    echo "    -> [$1] $(paint 'No Auto') $2"
}

# check NUMBER LABEL COMMAND... : OK if the command succeeds, otherwise a failure
check() {
    local num="$1" label="$2"; shift 2
    if "$@" > /dev/null 2>&1; then echo "    ok  $label"; else warn "[$num] $label is not installed"; fi
}

# finish [TRAILER...]: print the summary table, the [No Auto] list and the failures; exit 1 on failure.
finish() {
    local row status num label
    echo
    echo "================ Summary ================"
    for row in ${RESULTS[@]+"${RESULTS[@]}"}; do
        IFS='|' read -r status num label <<< "$row"
        printf '  [%-4s] %s  %s\n' "$num" "$(paint "$status")" "$label"
    done
    echo "========================================="

    if [ "${#MANUAL[@]}" -gt 0 ]; then
        echo
        echo "[No Auto] Do these by hand (same numbers as readme.md):"
        printf '  %s\n' "${MANUAL[@]}"
    fi
    [ "$#" -gt 0 ] && { echo; printf '%s\n' "$@"; }

    if [ "${#FAILED[@]}" -gt 0 ]; then
        echo
        echo "${C_FAIL}Failed steps:${C_OFF}" >&2
        printf '  - %s\n' "${FAILED[@]}" >&2
        exit 1
    fi
    log "Done: no failures"
}
