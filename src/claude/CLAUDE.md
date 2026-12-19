# Environment notes (from ~/projects/dotfiles)

- Agent shells load only PATH/exports: no aliases, functions or shell options.
  `rm`, `cp`, `cd` are the plain commands.
- Node comes from mise, which follows each repo's `.nvmrc` /
  `.tool-versions`. pnpm comes from Homebrew and switches itself to the
  repo's `packageManager` version. nvm and Volta are not installed.
- In `~/projects/retool_development`, Python is the repo venv: run it as
  `mise x -- python` (shims don't activate the venv).
- Never `git push -f`; use `git push --force-with-lease --force-if-includes`.
- `.claude/settings.local.json`, `CLAUDE.local.md` and `mise.local.toml` are
  globally gitignored.
