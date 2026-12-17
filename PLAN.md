# Dotfiles modernization plan

Status: **Done (2026-12-16)**. Pushed to jeremiecarlson/dotfiles.
Written 2026-12-16 from an audit of this repo, upstream `alrra/dotfiles`, and `~/.bash_history` (9,100 commands since Apr 2025).

## 1. What you have today

- **Origin**: a 2025-04-08 snapshot of [alrra/dotfiles](https://github.com/alrra/dotfiles): bash, git, vim, tmux, plus macOS/Ubuntu install and preference scripts. Setup symlinks `~/.bashrc`, `~/.gitconfig`, `~/.vimrc` and the rest into `src/`.
- **Two clones, and the wrong one is live**:
  - `~/projects/dotfiles` is the live one (the symlinks point here). Its `origin` is **alrra's repo, not your fork**, and it holds 7 files of uncommitted edits.
  - `~/dotfiles-update` is your fork (`jeremiecarlson/dotfiles-update`, **public**). It's unused, and its only extra commit is a merge.
- **Upstream drift**: you're 45 commits behind. Upstream dropped Ubuntu, simplified the Homebrew setup, and switched to alrra's personal picks (VSCodium, Chromium, OpenCode, Mole). It also **deletes `cd..`, which you use 143 times**. A blind merge is the wrong move.
- **Shell**: Homebrew bash 5.3 in Ghostty. Startup takes about 0.26s, which is fine.

## 2. Usage findings (from your history)

| Signal | Count | Implication |
|---|---|---|
| `git …` typed out in full | 6,476 (71% of all commands) | Git config matters more than aliases |
| `g` alias / any git alias (`s`, `co`, `ca`, …) | **0** | All 25 git aliases are dead |
| Other shell aliases (26) and functions (10) | **0**, except `cd..` (143) and `cc` (3) | Delete them |
| `vim`, `tmux`, `e`, `t` | **0** | 905-line vimrc + 25 plugins + tmux.conf unused. Vim is still git's editor, though: `rebase --continue` 54×, merges |
| `caffeinate -isdm claude …` typed by hand | 122 | The `cc` alias can't take args (`--resume`, `-c`), so you bypass it |
| `git checkout dev` / `git pull` | 758 / 1,168 | Sync-dev loop |
| `git stash` + `git stash pop` | 170 | Autostash would remove these |
| `git rebase dev` + `--continue` | 107 + 54 | Same conflicts resolved repeatedly, so `rerere` helps |
| `git push -f` | 103 | Should be `--force-with-lease` |
| `gi tpull` / `gi tpush` / `gti` | 89 | Typo alias |
| `nvm` 46, `volta` 10, `node -v` 23 | — | Three Node managers fighting. In a login shell `node` resolves to **Volta's v22.23.4** while `web` pins **24.22.1** |
| `lsof -i :31xx` | 25 | Small `port` helper |
| `cd` | 376, into the same ~6 dirs | Optional: zoxide |
| History file | 9,100 / 10,000 cap | You'll start losing history soon. No timestamps |

## 3. Bugs and risks found

1. **`alias rm='rm -rf --'`** turns every `rm` into a recursive force delete. It also leaks into Claude Code's shell: it was active in the audit session.
2. **`cd()` runs `ls`** in non-interactive shells too, so every Claude Code / script `cd` dumps a directory listing.
3. **Retool lines in `bashrc` never run in Ghostty.** Ghostty starts a login shell, and `bash_profile` doesn't source `bashrc`. So `VIRTUAL_ENV`, `JAVA_HOME`, the unixodbc flags and `pnpm-switch` exist only in non-login subshells. Verified: they're empty in `bash -l -i`.
4. **The `cc` alias shadows `/usr/bin/cc`**, the C compiler.
5. **Identity and credential helpers were written into the tracked `gitconfig`** by `gh auth setup-git` / `git lfs install` / `git config --global`, because `~/.gitconfig` is a symlink. Pushing would put your work email in a public repo.
6. `~/.config/git/ignore` has the same line 5×, from a tool appending repeatedly.
7. Volta is **officially unmaintained**; its README recommends migrating to mise. `~/.nvm` holds 9 Node versions, Volta 5, pyenv 2.
8. `src/bin` puts opaque prebuilt binaries (`gzthermal`, `pngthermal`) on your `PATH`. They're unused.
9. `curlrc` spoofs a `Mozilla/5.0 Gecko` user agent and forces a progress bar for **every** curl call, including installers and scripts.

## 4. The plan

Each phase is one commit (or a few), and each is verified before the next starts.

### Phase 0: One repo, nothing lost
- In `~/projects/dotfiles`: commit the current uncommitted edits as-is (a snapshot), then point `origin` at your fork and add `upstream` = alrra.
- Before the first push, move `user.name/email`, the `gh` credential helpers and the `lfs` filter into `~/.gitconfig.local`, which is untracked.
- Delete `~/dotfiles-update` (nothing unique in it). Rename the GitHub repo `dotfiles-update` to `dotfiles` (stays public).
- **Verify**: `git status` clean, symlinks resolve, fork history contains the snapshot.

### Phase 1: Safety fixes
- Delete the `rm` alias.
- `cd()`: run `ls` only when interactive (`[[ $- == *i* ]]`).
- `cc`: becomes a function that passes arguments through: `caffeinate -isdm claude --dangerously-skip-permissions "$@"`. It keeps the name `cc`. Shadowing the compiler only affects a `cc` typed at the prompt; Makefiles and node-gyp run `/bin/sh`, which doesn't see bash functions.
- Move the Retool / JAVA / unixodbc lines out of tracked `bashrc` into `~/.bash.local`, which every shell loads. This fixes bug 3.
- **Verify**: `bash -n` and `shellcheck` pass. `bash -l -i` and `bash -i` give the same `JAVA_HOME`. `type rm` is not an alias. Claude Code `cd` is silent.

### Phase 2: Take what's good from upstream, then hard-fork
- Port by hand: `brew shellenv` simplification and dropping Intel, `LANG=en_US.UTF-8` fix, `tag.sort=version:refname`, `fetch --prune`, `PrettyPrint` → python3, removal of Ubuntu and Travis leftovers, `ttyfast` removal.
- Skip: VSCodium, Chromium (including `chrome.sh` → `chromium.sh`), 24-hour time, OpenCode, Mole, the brew alias renames, deleting `cd..`, Vim plugin bumps.
- **macOS preferences stay** (you ran them: ~95/100 checkable settings match). Make them match this Mac: Dock `tilesize` 48 (not 60), bottom-right hot corner = screen saver (5). **Drop the "Set computer name" block**: it renames the machine to `laptop`, but this one is `Q6XD4VG21L-11279`, which looks IT/MDM-assigned. Safari/TextEdit settings couldn't be checked (sandboxed) and are left as-is.
- From then on it's a hard fork. Keep the `upstream` remote only for an occasional `git log upstream/main` review.

### Phase 3: Delete what you don't use
- **Shell**: every alias except `cd..` (plus the renamed Claude alias); all 10 functions (`datauri`, `evm`, `h`, `s`, `resize-*`, …).
- **Git**: all 25 aliases. Nothing uses them.
- **Bin**: all of `src/bin`, plus its `PATH` entry in `~/.bash.local`.
- **Tmux**: `tmux.conf`, `reattach-to-user-namespace`, the tmux brew formula. Ghostty does splits.
- **Vim**: the 25 plugins and the 905-line vimrc go. A ~20-line vimrc stays, since vim remains the git editor.
- **Install scripts**: the `src/os/installs/**` tree (alrra's app list, ~40 scripts) is replaced by one `Brewfile` from `brew bundle dump`, which reflects what you actually have (bazel, k9s, helm, postgres@14, temurin, …).
- **Repo files**: Ubuntu code, `.github` CODEOWNERS/CoC/ubuntu+macos CI, link checker, markdownlint, `curlrc`. Keep a single shellcheck CI job.
- **Home dir**: the `~/.zshrc` stub (zsh last used Jan 2026); the duplicated `~/.config/git/ignore`, folded into the tracked gitignore.
- **Verify**: login shell starts with no errors; startup time ≤ today's; `shellcheck` passes.

### Phase 4: One toolchain manager (mise)
- Install mise and activate it in `bash_init`. It already reads the `.nvmrc` / `.tool-versions` your repos ship, and switches on `cd`.
- **pnpm**: rely on pnpm's built-in `packageManager` version switching. Delete `pnpm-switch`.
- **retool_development venv**: `mise.local.toml` with `_.python.venv` in that repo, so it activates only there (add `mise.local.toml` to the global gitignore). This replaces sourcing it in every shell.
- Remove the nvm lazy-loaders, Volta, and pyenv. Uninstall afterwards: `~/.volta`, `~/.nvm`, the `pyenv` formula, and the brew `yarn`/`pnpm` duplicates if mise covers them.
- **Verify**: `cd ~/projects/web && node -v` prints `v24.22.1`; `cd ~/projects/retool_development && node -v` prints `v22.23.4` and `python` is the venv's; `pnpm -v` matches `packageManager` in both.

### Phase 5: Git config tuned to your workflow
- `pull.rebase = true` + `rebase.autoStash = true`: replaces the 170 manual stash/pops.
- `rerere.enabled = true`: remembers conflict resolutions across your repeated `rebase dev`.
- `merge.conflictStyle = zdiff3`, `fetch.prune = true`, `branch.sort = -committerdate`.
- `push.useForceIfIncludes = true`, plus one git alias `pf = push --force-with-lease --force-if-includes` as a safer `push -f`.
- Shell `alias gi=git gti=git`. Existing `help.autoCorrect` already turns `tpull` into `pull`.
- **Verify**: `git config --list --show-origin`; a test rebase in a scratch repo.

### Phase 6: Small quality-of-life items (usage-driven)
- History: `HISTSIZE` and `HISTFILESIZE` to 100k, add `HISTTIMEFORMAT`.
- `port 3100` function: shows and optionally kills the listener (replaces `lsof -i :31xx`).
- Track the Ghostty config (1 line) in the repo.
- Optional, **only if you want them**: `zoxide` (`z web` instead of the 376 `cd`s) and `fzf` Ctrl-R history search.

### Phase 7: Docs and setup
- Rewrite `README.md` for your fork.
- `setup.sh` becomes: create symlinks → `brew bundle` → `mise install`.
- **Verify**: dry-run setup against a temp `$HOME`.

## 5. Decisions (2026-12-16)

1. **Vim**: keep a minimal (~20-line) vimrc as git's editor.
2. **macOS preferences**: keep them, updated to match this Mac (see Phase 2).
3. **Toolchain**: mise, replacing Volta + nvm + pyenv.
4. **Fork**: rename to `dotfiles`, keep public. Identity goes in `~/.gitconfig.local`.
5. **Claude alias**: keep `cc`, as an argument-passing function.

## 6. Outcome and deviations from the plan

- **Phase 0**: the fork had two real edits (IT-safe LSQuarantine, setup repo name). Kept via fast-forward. The old `jeremiecarlson/dotfiles` (a paulirish fork) was renamed to `dotfiles-paulirish` and archived, then this fork was renamed to `dotfiles`. Commits use the GitHub noreply email.
- **Phase 1**: went further than per-alias fixes. Agent shells (`CLAUDECODE`/`AI_AGENT`) now load only init, exports and `~/.bash.local`, because Claude Code's shell snapshot was importing every alias, function and `shopt`.
- **Phase 2**: merged upstream (instead of cherry-picking) so `main..upstream/main` stays meaningful, then reverted Chromium, 24h clock and the `cd..` removal.
- **Phase 3**: also found that `~/.config/git/ignore` was never read (`core.excludesFile` is set), so its `.claude/settings.local.json` and `CLAUDE.local.md` rules were inactive. Moved them into the tracked gitignore. Kept `~/.zshrc`: apps that spawn zsh need it for Homebrew's PATH.
- **Phase 4**: pyenv **kept**. The retool_development venv is built on pyenv's Python 3.9.19 (EOL). mise manages Node plus the repo-scoped venv and unixodbc flags via `mise.local.toml`. Agent shells use mise shims: right Node/pnpm, but no venv auto-activation (use `mise x -- python`). Removed ~/.volta and ~/.nvm (3.4 GB).
- **Phase 5**: `pull.rebase` **not** set. Pulls are `dev` fast-forwards, and rebasing feature branches that merged `dev` would replay it.
- **Phase 6**: zoxide/fzf skipped (optional).
