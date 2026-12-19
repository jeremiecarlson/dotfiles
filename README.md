# dotfiles

My macOS setup: Bash, Git, a minimal Vim, Ghostty, mise, and a Brewfile.
Forked from [alrra/dotfiles](https://github.com/alrra/dotfiles) and trimmed
to what I actually use (see [PLAN.md](PLAN.md) for the audit behind it).

## Setup

```bash
bash -c "$(curl -LsS https://raw.github.com/jeremiecarlson/dotfiles/main/src/os/setup.sh)"
```

That downloads the repo, then:

1. symlinks `src/*` into `$HOME` and creates the untracked local files,
2. installs Xcode, Homebrew, the [`Brewfile`](Brewfile) (accepting
   Microsoft's ODBC driver license), Git LFS, Claude Code, and mise tools,
   and makes Homebrew's Bash the login shell,
3. applies macOS preferences (`src/os/preferences/macos`), including
   Touch ID for `sudo`,
4. signs in to GitHub with `gh` (HTTPS, no SSH key) and points the repo
   at this fork.

### With an agent

Run the one-liner above yourself (it needs `sudo` and a few GUI prompts),
then `cd ~/projects/dotfiles && claude` and ask it to finish setting up the
Mac. It follows [AGENTS.md](AGENTS.md): it fills in the checklist below
(asking you for values) and runs `scripts/doctor.sh` until everything passes.

### After setup (manual, per machine)

- [ ] Put your name and email in `~/.gitconfig.local` (commits fail until
      you do; use the GitHub noreply address for this repo).
- [ ] Add work settings to `~/.bash.local` (e.g. `RETOOL_PLATFORM_ENG`,
      `JAVA_HOME`, Claude Code telemetry).
- [ ] Sign in to Claude Code (`claude`) and install its plugins.
- [ ] In each big work repo: `mise install`, then
      `git config core.fsmonitor true && git config core.untrackedCache true && git maintenance start`.
- [ ] In `retool_development`: recreate `pyvenv` and add a
      `mise.local.toml` with `[env] _.python.venv = { path = "pyvenv" }`
      plus the unixodbc `LDFLAGS`/`CPPFLAGS`.

Refresh the Brewfile after installing or removing something:

```bash
brew bundle dump --file=Brewfile --force
```

## What's in it

| Path | Notes |
|---|---|
| `src/shell` | Bash config. Agent shells (`CLAUDECODE` / `AI_AGENT` set) load only `bash_init`, `bash_exports` and `~/.bash.local`. No aliases, functions or options. |
| `src/git` | Git config tuned for a rebase-on-`dev` workflow (autostash, rerere, zdiff3, `git pf`). |
| `src/mise` | Global mise config: Node 24 by default, and repos' `.nvmrc` files are honored. |
| `src/vim` | ~25-line vimrc. Vim is only Git's editor. |
| `src/ghostty` | Ghostty config. |

Handy bits: `cc` (Claude Code, Mac kept awake, args pass through),
`port 3100 [-k]`, `cd..`, and `gi`/`gti` for typos.

## Local, untracked settings

* `~/.bash.local`: machine- and work-specific exports and `PATH`.
* `~/.gitconfig.local`: name, email, credential helpers.
* `~/.claude/settings.json`: copied once from `src/claude/settings.json`,
  because Claude Code writes to it. Copy changes worth keeping back by hand.
* `mise.local.toml` (globally gitignored): per-repo environment,
  e.g. activating a virtualenv.

## Upstream

`upstream` is alrra/dotfiles. To review new changes:

```bash
git fetch upstream && git log --oneline main..upstream/main
```

Merge, then revert what doesn't fit (e.g. Chromium, VSCodium).
