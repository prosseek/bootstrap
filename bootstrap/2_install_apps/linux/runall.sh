#!/usr/bin/env bash
#
# runall.sh - run run.sh of every subfolder (apt, prereq), in alphabetical order.
# apt comes before prereq, which is the order we need: prereq/ uses zsh, git and curl from apt.

cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

for dir in */; do
    [ -f "$dir/run.sh" ] || continue
    echo "######## $dir"
    bash "$dir/run.sh"
done
