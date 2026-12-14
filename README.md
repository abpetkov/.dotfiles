# Dotfiles

## Setup

1. `xcode-select --install`
2. Install [Homebrew](https://brew.sh)
3. `git clone git@github.com:abpetkov/.dotfiles.git ~/.dotfiles`

## Secrets

Not in repo, create manually:

1. `~/.npmrc`
2. `mkdir -p ~/.config/secrets && touch ~/.config/secrets/secrets.env && chmod 600 ~/.config/secrets/secrets.env`

## ZSH

1. `ln -s ~/.dotfiles/zsh ~/.zsh`
2. `ln -s ~/.dotfiles/zshrc ~/.zshrc`
3. `. ~/.zshrc`

## Git

1. `brew install git-delta lazygit`
2. `~/.gitconfig`:
```bash
[include]
  path = ~/.dotfiles/git/config
```
3. `mkdir -p ~/Library/Application\ Support/lazygit`
4. `ln -sf ~/.dotfiles/lazygit/config.yml ~/Library/Application\ Support/lazygit/config.yml`

## Ghostty

1. `brew install --cask ghostty`
2. `mkdir -p ~/.config`
3. `ln -s ~/.dotfiles/ghostty ~/.config/ghostty`

## Herdr

1. `curl -fsSL https://herdr.dev/install.sh | sh`
2. `mkdir -p ~/.config/herdr`
3. `ln -s ~/.dotfiles/herdr/config.toml ~/.config/herdr/config.toml`
4. [herdr/README.md](herdr/README.md)

## Neovim

1. `brew install neovim`
2. `mkdir -p ~/.config`
3. `ln -s ~/.dotfiles/neovim ~/.config/nvim`
4. [neovim/README.md](neovim/README.md)

## Claude

1. `mkdir -p ~/.claude/skills`
2. `ln -s ~/.dotfiles/claude/settings.json ~/.claude/settings.json`
3. [claude/README.md](claude/README.md)

## Sublime Text

[sublime-text/README.md](sublime-text/README.md)

## iTerm2

[iterm2/README.md](iterm2/README.md)
