# gitsetup

Shared git configuration, aliases, helper scripts, bash prompt and completion.

`setup` points git and your `~/.bashrc` at files in this repo, so a `git pull`
updates the shared config and scripts. The optional global ignore file is copied.

## Install

```bash
git clone <this repo> ~/gitsetup
~/gitsetup/setup
```

`setup` is interactive and safe to re-run. It:

1. Optionally installs recommended packages (`apt-get`, non-MinGW only).
2. Asks for your name, email and (optionally) the editor git should use, and
   stores them with `git config --global`. Leaving the editor blank makes git
   use `$VISUAL` / `$EDITOR`.
3. Adds `[include] path = <repo>/gitconfig` to the top of `~/.gitconfig`, so
   anything personal in `~/.gitconfig` overrides the shared settings.
4. Asks whether to use Beyond Compare as the diff/merge tool (defaulting to
   yes only if `bcompare` is installed) and includes `gitconfig.bcompare` if so.
5. Optionally copies `gitignore` to `~/.gitignore` and sets `core.excludesfile`
   in your global Git config. A differing `~/.gitignore` is backed up first.
   Setup defaults to keeping your current file when it differs or Git is using
   another global ignore file. If a previous install relied on the shared
   `core.excludesfile` setting, rerun setup and opt in to keep using `~/.gitignore`.
6. Adds `source` lines for `.git-prompt.bash` and `.git-script-extras.bash` to
   `~/.bashrc` (not done on Windows/MinGW). The first gives a colored prompt
   with bold Git status flags (`*` unstaged, `+` staged, and `U` untracked).
   Setup asks whether to show `U` and remembers your choice on reruns.
   To override it in one repository, set `bash.showUntrackedFiles` in that
   repository's Git config. The prompt keeps the chroot/container name and xterm
   window title of the default prompt, and finds git's `__git_ps1` helper in the usual
   distro/Homebrew locations (skipping the prompt if there is none, e.g. in
   containers). The second puts `scripts/` on your `PATH` and loads their tab
   completion.

If you move the repo, rerun `setup` so the stored paths are updated.

If an older setup generated your `~/.gitconfig`, setup keeps its entries when
adding the shared include. Review and remove legacy settings where you want the
shared defaults to take effect. For example, a legacy `merge.tool = bcompare`
still selects Beyond Compare after you decline the optional include.

## Layout

| Path | Purpose |
|---|---|
| `gitconfig` | Shared git config (aliases, colors, defaults) |
| `gitconfig.bcompare` | Optional Beyond Compare diff/merge tool settings, included by `setup` on request |
| `gitignore` | Default global ignore patterns, copied to `~/.gitignore` by `setup` |
| `scripts/` | `git-*` commands, available as `git <name>` once on `PATH` |
| `git-script-completion.bash` | Tab completion for the scripts |
| `.git-prompt.bash`, `.git-script-extras.bash` | Sourced from `~/.bashrc` by `setup` |
| `.git-completion.bash` | Vendored copy of git's completion script (currently unused) |
| `archive/` | Retired scripts kept for reference; not on `PATH` |
| `setup` | Installer |

## Scripts

| Command | What it does |
|---|---|
| `git update-branch [<base>] [<rebase args>...]` | Interactive rebase of the current branch onto `<base>`, after saving `backup/update-branch/<branch>-<sha>`. With no base, uses `update-branch.base`, else the remote's default branch (e.g. `origin/main`). |
| `git publish [<remote>] [<push args>...]` | Push the current branch and set its upstream. Fails on a detached HEAD. |
| `git archive-branch <branch>` | Rename a branch to `backup/<branch>`. Refuses to overwrite an existing backup or touch the checked-out branch. |
| `git bulk-delete [-f] <pattern>` | Delete local branches matching a glob (e.g. `'backup/*'`) after confirmation. Uses `-d`; `-f` forces `-D`. Skips the checked-out branch. |
| `git delete-orig` | Delete `*.orig` files under the repo root. Mostly obsolete: `mergetool.keepBackup` is off, so merges no longer create them. |

### Per-repo configuration

| Key | Meaning |
|---|---|
| `update-branch.base` | Base for `git update-branch` when none is given, e.g. `git config update-branch.base origin/develop` |

## Aliases

Defined in `gitconfig`:

| Alias | Expands to |
|---|---|
| `graph` | `log --oneline --date-order --graph --all --decorate` |
| `root` | `rev-parse --show-toplevel` |
| `stage` / `unstage` | `add` / `reset --` |
| `recommit` | `commit -C HEAD@{1}` |
| `cane` | `commit --amend --no-edit` |
| `last` | `log -1 --stat` |
| `undo-commit` | `reset --soft HEAD~1` (keeps the changes staged) |

Notable defaults: `fetch.prune`, `pull.ff = only` (a diverged `git pull` is
refused; use `git pull --rebase`), `mergetool.keepBackup = false` and the
`histogram` diff algorithm.

## Roadmap

Carried over from the old `TODO.txt`:

- **Bash completion of repos over SSH**
  1. Hack version: basic listing via `ssh`, filtered through an argument with `grep`.
  2. Custom bash-completion?
- **Prompts in `setup` to create a tweaked ignore file** (building on the
  included `gitignore`).
