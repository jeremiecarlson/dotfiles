#!/bin/bash

# Check that this machine is set up the way the dotfiles expect.
# Exits non-zero if anything fails. Safe to run anytime (read-only).

# Checks run via `check`, and `bash -c '...'` bodies expand later on purpose.
# shellcheck disable=SC2016,SC2329

cd "$(dirname "${BASH_SOURCE[0]}")/.." \
    && . "src/os/utils.sh" \
    || exit 1

declare -r REPO="$(pwd)"
declare failures=0

check() {
    local -r msg="$1"; shift
    if "$@" &> /dev/null; then
        print_success "$msg"
    else
        print_error "$msg"
        failures=$((failures + 1))
    fi
}

links_ok() {
    local entry="" target=""

    # Entries of FILES_TO_SYMLINK: "dir/file" or "dir/file|target".
    while IFS= read -r entry; do
        if [[ "$entry" == *"|"* ]]; then
            target="$HOME/${entry#*|}"
        else
            target="$HOME/.${entry##*/}"
        fi
        # Compare files, not path text: ~/projects and ~/Projects are the
        # same folder on a case-insensitive disk.
        [ -L "$target" ] && [ "$target" -ef "$REPO/src/${entry%|*}" ] \
            || return 1
    done < <(sed -n '/FILES_TO_SYMLINK=(/,/^ *)/ s/^ *"\([^"]*\)"$/\1/p' \
                 src/os/create_symbolic_links.sh)
}

login_shell_clean() {
    ! env -u CLAUDECODE -u AI_AGENT bash -l -i -c true 2>&1 > /dev/null \
        | grep -qv 'job control\|process group'
}

print_in_purple "\n • Dotfiles doctor\n\n"

check "Symlinks point into $REPO" links_ok
check "Tracked Git config is active (via ~/.gitconfig)" \
    bash -c '[ "$(git config --global --includes rerere.enabled)" = true ]'
check "Git name and email set (~/.gitconfig.local)" \
    bash -c '[ -n "$(git config --global --includes user.name)" ] \
        && [ -n "$(git config --global --includes user.email)" ]'
check "Everything in the Brewfile is installed" \
    brew bundle check --no-upgrade --file="$REPO/Brewfile"
check "mise tools installed" \
    bash -c '[ -z "$(mise ls --missing 2> /dev/null)" ]'
check "GitHub CLI signed in" gh auth status
check "Claude Code on PATH" bash -lc 'command -v claude'
check "Touch ID for sudo" grep -q '^auth.*pam_tid.so' /etc/pam.d/sudo_local
check "Login shell is Homebrew's Bash (src/os/installs/macos/bash.sh)" \
    bash -c '[ "$(dscl . -read "/Users/$USER" UserShell)" = "UserShell: /opt/homebrew/bin/bash" ]'
check "Login shell starts without errors" login_shell_clean

printf "\n"
if [ "$failures" -eq 0 ]; then
    print_success "All good"
else
    print_error "$failures check(s) failed"
fi

exit "$failures"
