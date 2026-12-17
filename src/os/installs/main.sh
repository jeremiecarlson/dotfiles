#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")" \
    && . "../utils.sh"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

print_in_purple "\n • Installs\n\n"

./macos/xcode.sh
./macos/homebrew.sh

# `homebrew.sh` runs in its own process; load `brew` into this one.

eval "$(/opt/homebrew/bin/brew shellenv)"

execute \
    "brew bundle --file=../../../Brewfile" \
    "Install everything in the Brewfile"

execute \
    "mise install" \
    "Install tools from the mise config"
