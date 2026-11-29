#!/usr/bin/env bash

# Go to the folder of this script first, so it works from anywhere.
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

# Ask for the administrator password once, at the beginning (chsh.sh uses sudo).
sudo -v || { echo "Administrator authentication is required." >&2; exit 1; }

bash install.sh   # uv, Oh My Zsh
bash chsh.sh      # login shell = zsh
