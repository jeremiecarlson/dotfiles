# Agent guide

Personal macOS dotfiles (Bash, Git, mise, Brewfile). See README.md for what's
in here. Check the machine's state anytime with `scripts/doctor.sh`: read-only,
exits non-zero on failure.

## Setting up a new Mac

**You can't run `sudo`.** Agent shells have no terminal, so `sudo` can't ask
for a password. Several steps also need the GUI. Split the work:

1. Run `scripts/doctor.sh`. If it passes, the machine is already set up.
2. **The human runs, in a normal terminal** (it prompts for sudo, Xcode,
   Full Disk Access, and a browser sign-in to GitHub):

   ```bash
   ~/projects/dotfiles/src/os/setup.sh
   ```

   On a Mac without the repo, they run the one-liner in README.md instead.
   Tell them to run it, then wait for them to say it's done. Don't try to
   work around `sudo`.
3. **You then finish setup.** Ask the user for any values; don't guess:
   - Name and email in `~/.gitconfig.local` (`[user]`). For commits to this
     repo, use the GitHub noreply address (`gh api user` gives the id/login).
   - Work settings in `~/.bash.local`. Ask what they need; previously:
     `RETOOL_PLATFORM_ENG`, `JAVA_HOME="$(/usr/libexec/java_home)"`, and Claude
     Code OTEL telemetry exports.
   - For each work repo they clone into `~/projects`: `mise install`, then
     `git config core.fsmonitor true`, `git config core.untrackedCache true`,
     `git maintenance start`.
   - In `retool_development`: create the venv at `pyvenv` from the repo's
     requirements, then a `mise.local.toml` with
     `[env] _.python.venv = { path = "pyvenv" }` and
     `LDFLAGS`/`CPPFLAGS` pointing at `/opt/homebrew/opt/unixodbc`.
4. Run `scripts/doctor.sh` again until it passes. Tell the user to quit
   and reopen their terminal (the login shell may have changed).

## Changing this repo

- **Shell config is split by audience.** Agent shells (`CLAUDECODE` /
  `AI_AGENT` set) load only `bash_init`, `bash_exports`, and `~/.bash.local`.
  Keep aliases, functions, `shopt`, and prompt code out of those files.
- **No identity or secrets in tracked files**; the repo is public. Personal
  values go in `~/.gitconfig.local` / `~/.bash.local`. Tools that run
  `git config --global` write to the untracked `~/.gitconfig`.
- **Links**: add new dotfiles to `FILES_TO_SYMLINK` in
  `src/os/create_symbolic_links.sh` (`"dir/file"` → `~/.file`, or
  `"dir/file|path/under/home"`). `~/.claude/settings.json` is a copy, not a
  link (`create_local_config_files.sh`), because Claude Code writes to it.
- **Brewfile**: after installing or removing packages, run
  `brew bundle dump --file=Brewfile --force` and review the diff.
- **Before committing**: `scripts/lint/shell.sh` (CI runs it) and
  `scripts/doctor.sh`.
- **Upstream** is alrra/dotfiles. Review with `git log main..upstream/main`,
  merge (don't rebase; his commits are signed), and revert what doesn't fit.
