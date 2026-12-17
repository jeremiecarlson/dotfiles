# dotfiles

My macOS setup: Bash, Git, a minimal Vim, Ghostty, mise, and a Brewfile.
Forked from [alrra/dotfiles](https://github.com/alrra/dotfiles) and trimmed
to what I actually use (see [PLAN.md](PLAN.md) for the audit behind it).

## Setup

```bash
bash -c "$(curl -LsS https://raw.github.com/jeremiecarlson/dotfiles-update/main/src/os/setup.sh)"
```

That downloads the repo, then:

1. symlinks `src/*` into `$HOME` (`src/os/create_symbolic_links.sh`),
2. installs Xcode CLT, Homebrew, the [`Brewfile`](Brewfile), and mise tools,
3. applies macOS preferences (`src/os/preferences/macos`),
4. points the repo at this fork.

Refresh the Brewfile after installing or removing something:

```bash
brew bundle dump --file=Brewfile --force --describe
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
* `mise.local.toml` (globally gitignored): per-repo environment,
  e.g. activating a virtualenv.

## Upstream

`upstream` is alrra/dotfiles. To review new changes:

```bash
git fetch upstream && git log --oneline main..upstream/main
```

Merge, then revert what doesn't fit (e.g. Chromium, VSCodium).
