# dotfiles

My config for Fedora and macOS, managed with [chezmoi](https://chezmoi.io).

## New machine

Fedora:

```bash
sudo dnf install chezmoi
chezmoi init --apply Dragstra/dotfiles
```

macOS (also installs Homebrew):

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init --apply Dragstra/dotfiles
```

Then:

1. Sign in to 1Password and turn on **Settings > Developer > SSH agent**.
2. Run `gh auth login`.
3. On Fedora, make zsh the login shell: `chsh -s /usr/bin/zsh`.
4. On macOS, open Karabiner-Elements and allow the permissions it asks for. It makes
   Ctrl shortcuts and KDE's system shortcuts work like on Fedora, with a PC keyboard's
   Win key as Meta. In JetBrains IDEs, pick the same keymap as on Fedora.

## Daily use

| Command | Does |
|---|---|
| `chezmoi edit --apply ~/.zshrc` | Edit a file and apply it |
| `chezmoi add ~/.config/foo` | Start managing a file |
| `chezmoi diff` | Preview changes |
| `chezmoi update` | Pull and apply the latest version |
| `chezmoi cd` | Open the repo to commit and push |

Packages are listed in `.chezmoidata/packages.yaml`. On macOS, Node versions come from
mise: `dot_config/mise/config.toml`.
