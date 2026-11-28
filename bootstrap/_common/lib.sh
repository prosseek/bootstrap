# lib.sh - the one file every script under bootstrap/ (1_first_step, 2_install_apps ...)
# and the Mac settings scripts in setup_mac sources. Source it; do not run it.
#
#   source "$HOME/github/prosseek/bootstrap/bootstrap/_common/lib.sh"
#
# The place is fixed (absolute, under ~/github/prosseek), so no script needs a relative path.
# This file only loads the parts; each part is a small file in the same folder:
#   core.sh        log, warn, run_step, manual, check, finish      (any OS)
#   categories.sh  categories_ext, run_categories_ext              (any OS)
#   mac.sh         brew, defaults, System Settings panes ...       (macOS only)
#   linux.sh       linux_type ...                                  (Linux only)
# A function used by more than one script belongs in one of them.

COMMON_DIR="$HOME/github/prosseek/bootstrap/bootstrap/_common"

source "$COMMON_DIR/core.sh"        # first: the other parts use its functions and arrays
source "$COMMON_DIR/categories.sh"

case "$(uname -s)" in
    Darwin) source "$COMMON_DIR/mac.sh" ;;
    Linux)  source "$COMMON_DIR/linux.sh" ;;
esac
