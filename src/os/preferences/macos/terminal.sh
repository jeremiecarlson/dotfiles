#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")" \
    && . "../../utils.sh"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

print_in_purple "\n   Terminal\n\n"

execute "defaults write com.apple.terminal FocusFollowsMouse -string true" \
    "Make the focus automatically follow the mouse"

execute "defaults write com.apple.terminal SecureKeyboardEntry -bool true" \
    "Enable 'Secure Keyboard Entry'"

execute "defaults write com.apple.Terminal ShowLineMarks -int 0" \
    "Hide line marks"

execute "defaults write com.apple.terminal StringEncodings -array 4" \
    "Only use UTF-8"

execute "./set_terminal_theme.applescript" \
    "Set custom terminal theme"

# Ensure Touch ID is used when `sudo` is required.
#
# Use `sudo_local` (survives macOS updates and is included at the top
# of /etc/pam.d/sudo). Appending to /etc/pam.d/sudo itself put
# `pam_tid` after the password check, so Touch ID was never offered.

if ! grep -qs "^auth.*pam_tid.so" "/etc/pam.d/sudo_local"; then
    execute "sed 's/^#auth/auth/' /etc/pam.d/sudo_local.template \
                | sudo tee /etc/pam.d/sudo_local > /dev/null" \
        "Use Touch ID to authenticate sudo"
fi
