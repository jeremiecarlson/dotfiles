#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")" \
    && . "utils.sh"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

# Succeeds if a hard reset to `origin/main` would lose no local work.
# A fresh setup has no commits yet, only the files it just downloaded.

is_safe_to_reset() {
    git rev-parse --quiet --verify HEAD &> /dev/null \
        || return 0

    [ -z "$(git status --porcelain)" ] \
        && git merge-base --is-ancestor HEAD origin/main
}

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

main() {
    # GitHub over HTTPS, authenticated by `gh` (no SSH key needed).

    if ! gh auth status &> /dev/null; then
        gh auth login --git-protocol https --web \
            && gh auth setup-git \
            || return 1
    fi

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    print_in_purple "\n • Update content\n\n"

    ask_for_confirmation "Do you want to update the content from the 'dotfiles' directory?"

    if answer_is_yes; then
        if ! git fetch --all 1> /dev/null; then
            print_error "Update content (fetch failed)"
            return 1
        fi

        if ! is_safe_to_reset; then
            print_error "Update content (skipped: you have uncommitted changes or commits that aren't on origin/main)"
            return 1
        fi

        git reset --hard origin/main 1> /dev/null \
            && git checkout main &> /dev/null \
            && git clean -fd 1> /dev/null

        print_result $? "Update content"
    fi
}

main
