# Environment

Cross-platform dotfiles and bootstrap scripts for macOS and Linux (Ubuntu/Debian), managed with [GNU Stow](https://www.gnu.org/software/stow/).

## Quick Start

```bash
mkdir -p ~/dev
git clone https://github.com/imharrisonking/environment.git ~/dev/environment
cd ~/dev/environment

# 1. Install system packages and CLI tools (Homebrew on macOS, apt on Linux)
./packages/install

# 2. Symlink dotfiles into ~
./install
```

Restart your shell or run `source ~/.zshrc` once complete.

## What's Included

- **Shell**: Zsh + Oh-My-Zsh (`home/.zshrc`, `home/.profile`, `custom/`)
- **Editor**: Neovim (`home/.config/nvim/`)
- **Terminals & Multiplexing**: Rex (`home/.config/rex/`), Ghostty (`home/.config/ghostty/`), tmux (`home/.tmux.conf`)
- **AI Coding**: OpenCode (`home/.config/opencode/`, including the custom `koda` theme)
- **Window Management**: AeroSpace on macOS (`home/.aerospace.toml`), i3 on Linux (`home/.i3/`)
- **Git & Formatting**: `home/.gitconfig`, `home/.prettierrc`, `home/.clang-tidy`

## Repository Structure

```text
.
├── install                # Symlinks home/ into ~ via GNU Stow (backs up conflicting .profile/.zshrc)
├── custom/                # Sourced by .zshrc (environment, aliases, git shortcuts, history)
├── home/                  # Stowed directly into $HOME
│   ├── .zshrc
│   ├── .profile
│   ├── .gitconfig
│   ├── .tmux.conf
│   └── .config/           # nvim, opencode, rex, ghostty, etc.
└── packages/
    ├── install            # Cross-platform package & tool installer (macOS + Linux)
    └── group/
        ├── base-mac       # Homebrew formulae for macOS
        ├── mac            # Homebrew casks & macOS-only CLI tools
        ├── base-linux     # apt packages for Ubuntu/Debian
        └── <hostname>/    # Optional host-specific package lists
```

## Neovim via Bob

The package installer uses Bob rather than installing Neovim through apt or Homebrew.
It selects the current stable release and checks that the LSP logging API used by
the configuration is available. To install Bob/Neovim or repair an existing setup
without rerunning all package installs:

```bash
cd ~/dev/environment
git pull
bash packages/setup-neovim
exec zsh
```

Bob is installed using its official prebuilt installer if missing; Rust/Cargo
is not required. The installer needs `curl`, `unzip`, and CA certificates.
To select an exact release, run
`NVIM_VERSION=0.x.y bash packages/setup-neovim`, substituting a real release.
The shell puts `~/.local/share/bob/nvim-bin` ahead of system binaries. Check
`command -v nvim` and `nvim --version` after opening a new shell. Existing
system-managed Neovim installations are not automatically removed.

This verifies the Neovim executable and required API, not a full plugin startup.

## Machine-Specific Overrides & Secrets

- Put local, machine-specific, or work-only shell config in `~/.zshrc.local` (sourced automatically at the end of `~/.zshrc` if present, and never tracked in git).
- Never commit secrets or credentials (such as `~/.aws/credentials`, SSH private keys, or `home/.config/opencode/service.json`).
