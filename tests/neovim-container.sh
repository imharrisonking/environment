#!/bin/bash
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

# Mount only the inputs needed by this test, not credentials or the full home tree.
docker run --rm -i \
    -v "$REPO/packages:/workspace/packages:ro" \
    -v "$REPO/tests:/workspace/tests:ro" \
    -v "$REPO/home/.config/nvim/lua/custom/plugins:/workspace/home/.config/nvim/lua/custom/plugins:ro" \
    -w /workspace ubuntu:24.04 bash -s <<'CONTAINER'
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update -qq
apt-get install -y -qq curl ca-certificates unzip git build-essential imagemagick >/dev/null
useradd -m dev
su - dev -s /bin/bash -c '
    set -e
    bash /workspace/packages/setup-neovim
    export PATH="$HOME/.local/bin:$HOME/.local/share/bob/nvim-bin:$PATH"
    mkdir -p ~/plugins
    git -c advice.detachedHead=false clone -q --depth 1 --branch stable \
        https://github.com/folke/lazy.nvim.git ~/plugins/lazy.nvim
    cd /workspace
    PLUGIN_TEST_ROOT="$HOME/plugins" nvim --headless -u NONE -i NONE -l tests/neovim-plugins.lua
'
CONTAINER
