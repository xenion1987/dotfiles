# dotfiles

Personal configuration files managed with [chezmoi](https://www.chezmoi.io).
Supports **macOS** and **Linux (Fedora KDE)**.

The chezmoi source state lives in [`home/`](home) (see `.chezmoiroot`).
Templates (`*.tmpl`) are rendered per machine; OS-specific files are filtered
in [`home/.chezmoiignore`](home/.chezmoiignore).

## New machine

```sh
# macOS (Homebrew required: https://brew.sh)
brew install chezmoi
chezmoi init --apply xenion1987

# Fedora
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply xenion1987
```

`chezmoi init` asks once per machine for:

| Prompt          | Used for                                     |
| --------------- | -------------------------------------------- |
| `profile`       | `private` or `work`                          |
| `git.name`      | `user.name` in `~/.gitconfig`                |
| `git.email`     | `user.email` in `~/.gitconfig`               |
| `git.signingKey`| SSH signing key path (empty = no signing)    |

The answers are stored in `~/.config/chezmoi/chezmoi.toml` only and are
**never** committed. The identity for commits inside this repository is set
in its local `.git/config` only, together with the commit hooks:

```sh
git -C "$(chezmoi source-path)/.." config user.name  "<name>"
git -C "$(chezmoi source-path)/.." config user.email "<email>"
git -C "$(chezmoi source-path)/.." config core.hooksPath .githooks
```

On first apply chezmoi also:

- clones oh-my-zsh, Powerlevel10k, zsh plugins and TPM (`.chezmoiexternal.toml.tmpl`)
- installs the MesloLGS NF fonts
- installs packages: `Brewfile` on macOS, `.chezmoidata/packages.yaml` on Fedora
- installs atuin and the tmux plugins

## How chezmoi works

```text
GitHub (xenion1987/dotfiles)
        │  git clone / git pull
        ▼
Source state   ~/.local/share/chezmoi        ← local clone of this repo
        │  + ~/.config/chezmoi/chezmoi.toml   ← per-machine answers
        │  render templates, apply .chezmoiignore
        ▼
$HOME          ~/.zshrc, ~/.gitconfig, …     ← real files (copies)
```

chezmoi always applies the state of the **local clone**; it never fetches on
its own. `chezmoi apply` runs in this order:

1. `run_*_before_*` scripts
2. files, directories and externals (e.g. `~/.config/homebrew/Brewfile`)
3. `run_*_after_*` scripts (e.g. `brew bundle` with that Brewfile)

`run_onchange_` scripts re-run only when their rendered content changes (they
embed hashes of the files they depend on); `run_once_` scripts run once per
machine. The state is kept in `~/.config/chezmoi/chezmoistate.boltdb`.

## Making changes

### 1. Edit the source (preferred, required for templates)

```sh
chezmoi edit --apply ~/.zshrc   # edit the source file and apply it
```

Templates (`*.tmpl`, e.g. `.gitconfig`, `.stignore`) must be edited this way:
the file in `$HOME` is the rendered result with machine-specific values, which
must never go back into the repo.

### 2. Edit in `$HOME`, then take the change over

For changes made directly in `$HOME`, or by programs that rewrite their own
config (e.g. Claude Code `/config`):

```sh
chezmoi status          # managed files that differ (M = modified)
chezmoi diff            # details
chezmoi re-add          # copy changed files from $HOME back into the source
```

`chezmoi re-add` skips templates on purpose; transfer such changes by hand with
`chezmoi edit`.

### 3. Add a new file

```sh
chezmoi add ~/.config/foo/config.toml
chezmoi add --template ~/.config/bar.conf   # if it needs per-machine values
```

Files listed in `.chezmoiignore` (`*.local`, `Brewfile.local`, …) are refused.

### Commit and push

Changes only live in the local clone until they are committed and pushed:

```sh
chezmoi cd                      # shell in ~/.local/share/chezmoi
git status
git diff
git add -A
git commit -m "update: <package>: <what changed>"
git pull --rebase               # in case another machine pushed meanwhile
git push
exit
```

Without changing directories:

```sh
chezmoi git -- add -A
chezmoi git -- commit -m "update: <package>: <what changed>"
chezmoi git -- pull --rebase
chezmoi git -- push
```

Inside the clone the repository identity and the pre-commit guard apply
through its local `.git/config` (see [New machine](#new-machine)). `autoCommit`/`autoPush` are disabled on purpose, so every
change is reviewed before it reaches GitHub.

### Other machines

```sh
chezmoi update          # git pull + apply
```

If a managed file was changed locally in the meantime, `chezmoi apply` asks
before overwriting it. `chezmoi merge <file>` opens a three-way merge.

### Cheat sheet

| Situation                              | Command                                   |
| -------------------------------------- | ----------------------------------------- |
| Change a file deliberately             | `chezmoi edit --apply <file>`             |
| A program changed its config           | `chezmoi re-add`                          |
| Add a new file                         | `chezmoi add <file>`                      |
| What differs?                          | `chezmoi status` / `chezmoi diff`         |
| Send changes to GitHub                 | `chezmoi cd` → `git commit` → `git push`  |
| Get changes from other machines        | `chezmoi update`                          |

## Machine-specific and work data

Nothing traceable to an employer belongs in this repository. Put such
settings into unmanaged local files (listed in `.chezmoiignore`, so
`chezmoi add` refuses them):

| File                                   | Purpose                              |
| -------------------------------------- | ------------------------------------ |
| `~/.gitconfig.local`                   | extra git settings                   |
| `~/.zshrc.local`                       | zsh functions/settings               |
| `~/.sh.d/aliases.local`, `paths.local` | aliases, `PATHS_FIRST`/`PATHS_LAST`  |
| `~/.config/homebrew/Brewfile.local`    | additional Homebrew/uv packages      |

### Leak protection

A pre-commit hook ([`.githooks/pre-commit`](.githooks/pre-commit)) rejects
staged changes that contain any pattern from
`~/.config/dotfiles/deny-patterns` (one case-insensitive string per line).
The hook path is set in the repository's local `.git/config` (see
[New machine](#new-machine)). Start from the commented template:

```sh
mkdir -p ~/.config/dotfiles
cp "$(chezmoi source-path)/../docs/deny-patterns.example" ~/.config/dotfiles/deny-patterns
chmod 600 ~/.config/dotfiles/deny-patterns
```

Without active patterns the hook only prints a warning.

## Homebrew

`~/.config/homebrew/Brewfile` contains packages installed on request only,
no dependencies. It is applied by chezmoi whenever it changes.
Use `brew bundle cleanup` to find drift and add entries by hand; do not use
`brew bundle dump --force`, as it would add dependencies and work-only entries.

## Syncthing

See [docs/syncthing.md](docs/syncthing.md): managed files, replacing a
machine while keeping its device ID, and troubleshooting.
