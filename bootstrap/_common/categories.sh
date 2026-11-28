# categories.sh - one list file per category, e.g. essential.brewfile, essential.mas, essential.apt
# Loaded by lib.sh (needs core.sh: run_step). Do not run it, and do not source it directly: source lib.sh.
#
# The files are named "<category>.EXT" (essential.brewfile -> category "essential").

# categories_ext DIR EXT: print every category name found in DIR, one per line.
#   The glob lists the files. If nothing matches, bash leaves the pattern as plain text,
#   so -f (is it a regular file?) filters that case out.
categories_ext() {
    local dir="$1" ext="$2" f
    for f in "$dir"/*."$ext"; do
        [ -f "$f" ] && { f="${f##*/}"; echo "${f%."$ext"}"; }
    done
}

# CURRENT = the category being processed. run_step calls a function without arguments,
# so the function reads the category from this global variable.
CURRENT=""

# run_categories_ext DIR EXT FUNCTION [CATEGORY]
# Run FUNCTION once for the given category, or once for every category when none is given.
# FUNCTION finds its file as "$DIR/$CURRENT.EXT". Each run is one row in the summary table.
run_categories_ext() {
    local dir="$1" ext="$2" fn="$3" list c
    # $4 given: only that one. Not given: all of them (newlines turned into spaces).
    list="${4:-$(categories_ext "$dir" "$ext" | tr '\n' ' ')}"
    # $list is not quoted on purpose: bash splits it at the spaces, one loop turn per category.
    for c in $list; do
        CURRENT="$c"
        run_step "$c" "$c.$ext" "$fn"
    done
}
