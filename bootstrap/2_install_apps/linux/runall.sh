#!/usr/bin/env bash
#
# runall.sh - run run.sh of every subfolder (apt, curl), in alphabetical order.
# apt comes before curl, which is the order we need: curl/ uses zsh, git and curl from apt.

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

for dir in */; do
    [ -f "$dir/run.sh" ] || continue
    echo "######## $dir"
    bash "$dir/run.sh"
done
