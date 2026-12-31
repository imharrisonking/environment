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

## AI Harnesses, Skills & MCPs (`harrison-os`)

After installing dotfiles above, clone `harrison-os` into `~/dev/harrison-os` and
sync all OpenCode, Google Antigravity, and T3 Code skills and MCP configs from the
canonical `mcps/manifest.json`:

```bash
git clone https://github.com/imharrisonking/harrison-os.git ~/dev/harrison-os
cd ~/dev/harrison-os
uv sync
uv run scripts/sync-antigravity-skills.py
uv run scripts/sync-mcps.py
```

For T3 Code MCP sync (`uv run scripts/sync-mcps.py --t3-plan` via `mcp-manage`),
local secrets (`/keys`), OAuth sign-ins, and Obsidian Headless Sync, follow the
full new-machine bootstrap checklist in `~/dev/harrison-os/brain/setup.md`.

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

`packages/setup-neovim` also installs a checksum-verified, pinned Tree-sitter CLI
using `packages/setup-neovim-tools`. The Treesitter configuration uses the rewritten
`main` API (Neovim 0.12+), installs missing parsers asynchronously with two compile
jobs, and enables highlighting and indentation once parsers are available.

Notebook integration (Molten, Jupytext conversion, and image.nvim) has been removed.
Snacks image support remains enabled. ImageMagick is included in both package
lists for image tooling and Markdown math; Lazy's rock support is disabled because
the configured plugins no longer require it. On an existing Ubuntu machine, run:

```bash
sudo apt update
sudo apt install -y build-essential imagemagick curl ca-certificates unzip git tar
bash packages/setup-neovim-tools
```

After pulling these configuration changes, open Neovim and run
`:Lazy update nvim-treesitter nvim-treesitter-textobjects`, then reopen
Neovim and let parser installation finish. Existing failed rock caches are not
deleted, but are no longer used by this setup. Use `:Lazy clean` to remove plugins
no longer in your configuration (review the list before confirming).

### Testing Neovim plugins

```bash
bash tests/neovim-container.sh
```

This uses a disposable Ubuntu 24.04 container and non-root user, installs Bob and
the Tree-sitter CLI, and fetches fresh plugin checkouts. It checks all configured
parser installs, Lua highlighting/indentation, textobject movement and mappings,
and the absence of the removed notebook integration/hererocks. It needs Docker and internet access.
It does not load the entire editor configuration or verify terminal image rendering.

## Machine-Specific Overrides & Secrets

- Put local, machine-specific, or work-only shell config in `~/.zshrc.local` (sourced automatically at the end of `~/.zshrc` if present, and never tracked in git).
- Never commit secrets or credentials (such as `~/.aws/credentials`, SSH private keys, or `home/.config/opencode/service.json`).
