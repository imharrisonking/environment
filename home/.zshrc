# Oh-My-Zsh configuration
if [[ "$OSTYPE" == "darwin"* ]]; then
  export ZSH=~/.oh-my-zsh
else
  # Linux typically uses system-wide installation
  if [ -d "/usr/share/oh-my-zsh" ]; then
    export ZSH=/usr/share/oh-my-zsh
  else
    export ZSH=~/.oh-my-zsh
  fi
fi

# Theme configuration
ZSH_THEME="refined"

# Oh-My-Zsh settings
# Uncomment the following line to use case-sensitive completion.
# CASE_SENSITIVE="true"

# Uncomment the following line to disable bi-weekly auto-update checks.
# DISABLE_AUTO_UPDATE="true"

# Uncomment the following line to change how often to auto-update (in days).
# export UPDATE_ZSH_DAYS=13

# Uncomment the following line to disable colors in ls.
# DISABLE_LS_COLORS="true"

# Uncomment the following line to disable auto-setting terminal title.
DISABLE_AUTO_TITLE="true"

# Uncomment the following line to enable command auto-correction.
# ENABLE_CORRECTION="true"

# Uncomment the following line to display red dots whilst waiting for completion.
# COMPLETION_WAITING_DOTS="true"

# Uncomment the following line if you want to disable marking untracked files
# under VCS as dirty. This makes repository status check for large repositories
# much, much faster.
# DISABLE_UNTRACKED_FILES_DIRTY="true"

# Uncomment the following line if you want to change the command execution time
# stamp shown in the history command output.
# The optional three formats: "mm/dd/yyyy"|"dd.mm.yyyy"|"yyyy-mm-dd"
# HIST_STAMPS="mm/dd/yyyy"

# Would you like to use another custom folder than $ZSH/custom?
# ZSH_CUSTOM=/path/to/new-custom-folder

# Plugins
plugins=(git npm vi-mode)
command -v fzf >/dev/null 2>&1 && plugins+=(fzf)

# Load Oh-My-Zsh
[ -f "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
# if [[ -n $SSH_CONNECTION ]]; then
#   export EDITOR='vim'
# else
#   export EDITOR='mvim'
# fi

# Custom configurations
# Resolve this file's symlink rather than assuming a clone location.
ENVIRONMENT_DIR="${${(%):-%x}:A:h:h}"
for f in "$ENVIRONMENT_DIR"/custom/*(N.); do source "$f"; done

# Shell autoloads and completions (Oh-My-Zsh already runs compinit)
autoload -U promptinit
promptinit
autoload -U bashcompinit
bashcompinit
setopt NO_BEEP
command -v aws_completer >/dev/null 2>&1 && complete -C aws_completer aws

# Eval command support
if [[ $1 == eval ]]
then
	"$@"
	set --
fi

# Development environment
[ -f ~/dev/.env ] && source ~/dev/.env

# FZF configuration
if [[ "$OSTYPE" == "linux"* ]]; then
  [ -f /usr/share/fzf/key-bindings.zsh ] && source /usr/share/fzf/key-bindings.zsh
  [ -f /usr/share/fzf/completion.zsh ] && source /usr/share/fzf/completion.zsh
fi
[ -f ~/.fzf.zsh ] && source ~/.fzf.zsh

# Development tools PATH
export PATH=$HOME/.sst/bin:$PATH
export PATH=$HOME/.opencode/bin:$PATH
# bob-nvim version manager
export PATH="$HOME/.cargo/bin:$PATH"
export PATH="$HOME/.local/share/bob/nvim-bin:$PATH"
export PATH="$HOME/.platformio/penv/bin:$PATH"

# Use Homebrew Python 3.14 globally instead of PlatformIO's private Python.
if [ -d /opt/homebrew/opt/python@3.14/bin ]; then
  export PATH="/opt/homebrew/opt/python@3.14/libexec/bin:/opt/homebrew/opt/python@3.14/bin:$PATH"
elif [ -d /usr/local/opt/python@3.14/bin ]; then
  export PATH="/usr/local/opt/python@3.14/libexec/bin:/usr/local/opt/python@3.14/bin:$PATH"
fi

bob use >/dev/null 2>&1 || true
# Spark 3.5 requires Java 8, 11 or 17; prefer Homebrew's Java 17.
if [ -d /opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home ]; then
  export JAVA_HOME="/opt/homebrew/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
  export PATH="$JAVA_HOME/bin:$PATH"
elif [ -d /usr/local/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home ]; then
  export JAVA_HOME="/usr/local/opt/openjdk@17/libexec/openjdk.jdk/Contents/Home"
  export PATH="$JAVA_HOME/bin:$PATH"
fi

# Homebrew LLVM is keg-only (deliberately not linked into /opt/homebrew/bin
# to avoid clashing with Apple's clang). Add its bin dir so clang-tidy,
# the newer clangd, llvm-symbolizer, etc. are callable by name.
if [ -d /opt/homebrew/opt/llvm/bin ]; then
  export PATH="/opt/homebrew/opt/llvm/bin:$PATH"
elif [ -d /usr/local/opt/llvm/bin ]; then
  export PATH="/usr/local/opt/llvm/bin:$PATH"
fi

# tmux: keep its server socket out of macOS's /tmp purge zone.
# macOS's daily periodic cleanup (110.clean-tmps) removes /tmp files not
# accessed in 3+ days. If that deletes the tmux socket, a running server is
# orphaned: new clients (`tmux attach`), vim-tmux-navigator's `tmux select-pane`
# hand-offs and tpipeline refreshes all fail with "no server running" even
# though the server is still alive. tmux 3.6 only honours TMUX_TMPDIR for
# named (-L) sockets, not the default one, so pin the socket to an explicit
# persistent path instead.
export TMUX_SOCK="$HOME/.cache/tmux/main"
[[ -d "$HOME/.cache/tmux" ]] || mkdir -p "$HOME/.cache/tmux"
tmux() {
  # Route interactive tmux calls to the stable socket path, unless the caller
  # already chose a socket with -S/-L. Clients spawned from inside a pane
  # don't need this: they resolve the socket from the $TMUX env var.
  if [[ "$1" = -S* || "$1" = -L* ]]; then
    command tmux "$@"
  else
    command tmux -S "$TMUX_SOCK" "$@"
  fi
}

# Zoxide initialization
command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init zsh)"

# Corporate certificates
if [ -f "$HOME/.certs/combined-corporate-certs.pem" ]; then
  export NODE_EXTRA_CA_CERTS="$HOME/.certs/combined-corporate-certs.pem"
fi

# UV/Python certificate configuration
if [ -f "$HOME/.certs/uv-certs.pem" ]; then
  export SSL_CERT_FILE="$HOME/.certs/uv-certs.pem"
  export REQUESTS_CA_BUNDLE="$HOME/.certs/uv-certs.pem"
  export CURL_CA_BUNDLE="$HOME/.certs/uv-certs.pem"
fi

# Neovim LSP log cleanup function
nvim-log-cleanup() {
    ~/.local/bin/nvim-log-cleanup.sh
}

# Yazi shortcut
alias y='yazi'

# NVM configuration
export NVM_DIR="$([ -z "${XDG_CONFIG_HOME-}" ] && printf %s "${HOME}/.nvm" || printf %s "${XDG_CONFIG_HOME}/nvm")"
[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh" # This loads nvm
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

# Added by Antigravity
[ -d "$HOME/.antigravity/antigravity/bin" ] && export PATH="$HOME/.antigravity/antigravity/bin:$PATH"

# Clear screen while keeping multi-line prompts visible.
# Ctrl+L / Ctrl+Shift+L usually both send ^L in terminal emulators.
clear-screen-with-padding() {
  zle -I
  command clear
  zle reset-prompt
}

zle -N clear-screen-with-padding
bindkey '^L' clear-screen-with-padding

# vi-mode installs its own keymaps, so bind clear-screen there too.
bindkey -M viins '^L' clear-screen-with-padding
bindkey -M vicmd '^L' clear-screen-with-padding

# Jira CLI configuration (macOS Keychain)
if [[ "$OSTYPE" == "darwin"* ]] && command -v security >/dev/null 2>&1; then
  JIRA_API_TOKEN="$(security find-generic-password -a "$USER" -s "jira-api-token" -w 2>/dev/null || true)"
  [ -n "$JIRA_API_TOKEN" ] && export JIRA_API_TOKEN
fi

# Generated for envman. Do not edit.
[ -s "$HOME/.config/envman/load.sh" ] && source "$HOME/.config/envman/load.sh"

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"

# Ensure ~/.local/bin is in PATH
export PATH="$HOME/.local/bin:$PATH"

# Machine-local overrides (untracked)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"
