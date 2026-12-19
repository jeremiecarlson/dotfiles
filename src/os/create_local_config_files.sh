#!/bin/bash

cd "$(dirname "${BASH_SOURCE[0]}")" \
    && . "utils.sh"

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

create_bash_local() {
    local -r FILE_PATH="$HOME/.bash.local"

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    if [ ! -e "$FILE_PATH" ]; then
        printf "%s\n" \
"#!/bin/bash

# Machine- and work-specific exports and PATH additions." \
        >> "$FILE_PATH"
    fi

    print_result $? "$FILE_PATH"

}

# ~/.gitconfig is a real, untracked file that includes the tracked
# config, so tools running `git config --global` (gh, git-lfs,
# scalar, ...) don't write into the dotfiles repo.

create_gitconfig() {
    local -r FILE_PATH="$HOME/.gitconfig"
    local -r TRACKED="$(cd .. && pwd)/git/gitconfig"

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    if [ -L "$FILE_PATH" ]; then
        rm "$FILE_PATH"
    fi

    # The file may already exist without the include (e.g. `gh auth login`
    # ran before setup), so check for the include, not the file.

    if ! grep -qsF "path = $TRACKED" "$FILE_PATH"; then
        printf "%s\n" \
            "# Untracked: tools that run \`git config --global\` write here." \
            "[include]" \
            "    path = $TRACKED" \
            >> "$FILE_PATH"
    fi

    print_result $? "$FILE_PATH"
}

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

create_gitconfig_local() {
    local -r FILE_PATH="$HOME/.gitconfig.local"

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    if [ ! -e "$FILE_PATH" ]; then
        printf "%s\n" \
"[commit]

    # Sign commits using GPG.
    # https://help.github.com/articles/signing-commits-using-gpg/

    # gpgsign = true

[user]

    name =
    email =
    # signingkey =" \
        >> "$FILE_PATH"
    fi

    print_result $? "$FILE_PATH"
}

# Claude Code writes its own state to ~/.claude/settings.json, so copy
# the tracked defaults instead of linking them into the repo.

create_claude_settings() {
    local -r FILE_PATH="$HOME/.claude/settings.json"

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    if [ -L "$FILE_PATH" ]; then
        rm "$FILE_PATH"
    fi

    if [ ! -e "$FILE_PATH" ]; then
        mkdir -p "$(dirname "$FILE_PATH")" \
            && cp "../claude/settings.json" "$FILE_PATH"
    fi

    print_result $? "$FILE_PATH"
}

create_vimrc_local() {
    local -r FILE_PATH="$HOME/.vimrc.local"

    # - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

    if [ ! -e "$FILE_PATH" ]; then
        printf "" >> "$FILE_PATH"
    fi

    print_result $? "$FILE_PATH"
}

# - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - - -

main() {
    print_in_purple "\n • Create local config files\n\n"

    create_bash_local
    create_claude_settings
    create_gitconfig
    create_gitconfig_local
    create_vimrc_local
}

main
