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
**never** committed. Commits inside this repository always use the public
identity from [`home/dot_config/git/private-identity`](home/dot_config/git/private-identity)
(via `includeIf`).

On first apply chezmoi also:

- clones oh-my-zsh, Powerlevel10k, zsh plugins and TPM (`.chezmoiexternal.toml.tmpl`)
- installs the MesloLGS NF fonts
- installs packages: `Brewfile` on macOS, `.chezmoidata/packages.yaml` on Fedora
- installs atuin and the tmux plugins

## Daily use

```sh
chezmoi update           # pull and apply
chezmoi diff             # what would change in $HOME
chezmoi edit ~/.zshrc    # edit the source file
chezmoi re-add           # take over changes that programs made to managed files
chezmoi cd               # shell in the source directory
```

`chezmoi re-add` skips templates; edit those with `chezmoi edit`.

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
The hook path is set automatically through the private identity include.

## Homebrew

`~/.config/homebrew/Brewfile` contains packages installed on request only,
no dependencies. It is applied by chezmoi whenever it changes.
Use `brew bundle cleanup` to find drift and add entries by hand; do not use
`brew bundle dump --force`, as it would add dependencies and work-only entries.
