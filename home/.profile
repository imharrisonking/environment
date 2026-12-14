# Resolve ~/.profile back to the repo, including relative symlink targets.
_environment_profile="$HOME/.profile"
while [ -L "$_environment_profile" ]; do
    _environment_target=$(readlink "$_environment_profile")
    case "$_environment_target" in
        /*) _environment_profile="$_environment_target" ;;
        *) _environment_profile="$(dirname "$_environment_profile")/$_environment_target" ;;
    esac
done
ENVIRONMENT_DIR="$(cd "$(dirname "$_environment_profile")/.." && pwd)"
if [ -f "$ENVIRONMENT_DIR/custom/environment" ]; then
    . "$ENVIRONMENT_DIR/custom/environment"
fi
unset _environment_profile _environment_target

. "$HOME/.cargo/env"
# bob-nvim global PATH (added)
export PATH="$HOME/.cargo/bin:$HOME/.local/share/bob/nvim-bin:$PATH"
# Per-directory auto switch if available (safe no-op)
if command -v bob >/dev/null 2>&1; then
  bob use >/dev/null 2>&1 || true
fi
