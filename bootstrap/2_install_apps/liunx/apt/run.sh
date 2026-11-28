#!/usr/bin/env bash

# Go to the folder of this script first, so it works from anywhere.
cd "$(dirname "${BASH_SOURCE[0]}")" || exit 1

# Ask for the administrator password once, at the beginning.
sudo -v || { echo "Administrator authentication is required." >&2; exit 1; }

bash install.sh essential   # only aptfile/essential.apt

#bash install.sh all        # every aptfile/*.apt
