#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")" \
    && . "../../utils.sh"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

# The shell config is Bash-only and needs a newer Bash than the 3.2 that
# macOS ships. Without this, terminals start Zsh and load none of it.

declare -r NEW_SHELL="/opt/homebrew/bin/bash"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

print_in_purple "\n   Login shell\n\n"

# A login shell that doesn't exist would break every new terminal.

if [ ! -x "$NEW_SHELL" ]; then
    print_error "$NEW_SHELL is not installed"
    exit 1
fi

if ! grep -qxF "$NEW_SHELL" /etc/shells; then
    printf "%s\n" "$NEW_SHELL" | sudo tee -a /etc/shells > /dev/null
    print_result $? "Add $NEW_SHELL to /etc/shells" || exit 1
fi

if [ "$(dscl . -read "/Users/$USER" UserShell)" != "UserShell: $NEW_SHELL" ]; then
    sudo chsh -s "$NEW_SHELL" "$USER" > /dev/null
fi

print_result $? "Use $NEW_SHELL as the login shell"
