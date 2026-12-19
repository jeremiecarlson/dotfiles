#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")" \
    && . "../utils.sh"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

print_in_purple "\n • Installs\n\n"

./macos/xcode.sh
./macos/homebrew.sh

# `homebrew.sh` runs in its own process; load `brew` into this one.

eval "$(/opt/homebrew/bin/brew shellenv)"

# Microsoft's ODBC driver formulae require accepting their license.

execute \
    "HOMEBREW_ACCEPT_EULA=Y brew bundle --file=../../../Brewfile" \
    "Install everything in the Brewfile"

./macos/bash.sh

execute \
    "git lfs install" \
    "Set up Git LFS"

# Claude Code uses its own (self-updating) installer.

if ! command -v claude &> /dev/null && [ ! -x "$HOME/.local/bin/claude" ]; then
    execute \
        "curl -fsSL https://claude.ai/install.sh | bash" \
        "Install Claude Code"
fi

execute \
    "mise install" \
    "Install tools from the mise config"
