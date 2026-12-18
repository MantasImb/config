#!/bin/bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
DRY_RUN=false
case "${1:-}" in
  --dry-run) DRY_RUN=true ;;
  --help|-h)
    echo "Usage: bash bootstrap.sh [--dry-run]"
    echo "Install macOS tools, link configs with backups, and install tmux plugins."
    exit 0 ;;
  '') ;;
  *) echo "Unknown option: $1" >&2; exit 1 ;;
esac
[[ $# -le 1 ]] || { echo "Expected at most one option." >&2; exit 1; }
[[ "$(uname -s)" == Darwin ]] || { echo "This setup requires macOS." >&2; exit 1; }

run() {
  if "$DRY_RUN"; then
    printf 'Would run:'; printf ' %q' "$@"; printf '\n'
  else
    "$@"
  fi
}

backup() {
  local destination="$1.backup.$(date +%Y%m%d%H%M%S).$$"
  run mv "$1" "$destination"
  echo "Backup: $destination"
}

link_file() {
  local source="$1" target="$2"
  if [[ "$source" -ef "$target" ]]; then
    echo "Already linked: $target"
    return
  fi
  run mkdir -p "$(dirname "$target")"
  if [[ -e "$target" || -L "$target" ]]; then
    backup "$target"
  fi
  run ln -s "$source" "$target"
}

# Homebrew may not be on PATH in a fresh login shell.
if command -v brew >/dev/null 2>&1; then
  BREW="$(command -v brew)"
elif [[ -x /opt/homebrew/bin/brew ]]; then
  BREW=/opt/homebrew/bin/brew
elif [[ -x /usr/local/bin/brew ]]; then
  BREW=/usr/local/bin/brew
else
  if "$DRY_RUN"; then
    echo "Would download and run the official Homebrew installer (may prompt for sudo/Command Line Tools)."
  else
    installer="$(mktemp)"
    trap 'rm -f "$installer"' EXIT
    curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh -o "$installer"
    /bin/bash "$installer"
    rm -f "$installer"
    trap - EXIT
  fi
  if [[ "$(uname -m)" == arm64 ]]; then BREW=/opt/homebrew/bin/brew; else BREW=/usr/local/bin/brew; fi
fi

if ! "$DRY_RUN"; then eval "$("$BREW" shellenv)"; fi
# Rerunning setup installs missing dependencies without upgrading existing ones.
run env HOMEBREW_BUNDLE_NO_UPGRADE=1 "$BREW" bundle install --file="$ROOT/Brewfile"

# Support cloning elsewhere while keeping the paths used by the existing configs.
for directory in aerospace ghostty nvim scripts shell tmux; do
  link_file "$ROOT/$directory" "$HOME/.config/$directory"
done
link_file "$ROOT/tmux/tmux.conf" "$HOME/.tmux.conf"
for script in ready-tmux tmux-sessionizer; do
  link_file "$ROOT/scripts/$script" "$HOME/.local/bin/$script"
done
run mkdir -p "$HOME/repos"

shell_line='source "$HOME/.config/shell/zshrc"'
if [[ -f "$HOME/.zshrc" ]] && grep -Fqx "$shell_line" "$HOME/.zshrc"; then
  echo "Shell configuration already connected."
elif "$DRY_RUN"; then
  echo "Would back up ~/.zshrc if present and append: $shell_line"
else
  # Copy rather than move: preserve existing symlinks and their targets.
  if [[ -e "$HOME/.zshrc" ]]; then
    cp -p "$HOME/.zshrc" "$HOME/.zshrc.backup.$(date +%Y%m%d%H%M%S).$$"
  elif [[ -L "$HOME/.zshrc" ]]; then
    backup "$HOME/.zshrc"
  fi
  printf '\n# Shared dotfiles configuration\n%s\n' "$shell_line" >> "$HOME/.zshrc"
fi

tpm="$HOME/.tmux/plugins/tpm"
if [[ ! -e "$tpm" && ! -L "$tpm" ]]; then
  run mkdir -p "$(dirname "$tpm")"
  run git clone --depth 1 https://github.com/tmux-plugins/tpm "$tpm"
elif [[ ! -x "$tpm/bin/install_plugins" ]]; then
  echo "Existing $tpm is not a TPM installation; move it aside and rerun." >&2
  exit 1
fi

if "$DRY_RUN"; then
  echo "Would install tmux plugins using TPM on an isolated tmux server."
else
  # TPM needs a server for its environment. Leave existing tmux sessions alone.
  socket_name="dotfiles-bootstrap-$$"
  trap 'tmux -L "$socket_name" kill-server >/dev/null 2>&1 || true' EXIT
  tmux -L "$socket_name" -f /dev/null new-session -d -s bootstrap
  tmux -L "$socket_name" set-environment -g TMUX_PLUGIN_MANAGER_PATH "$HOME/.tmux/plugins/"
  socket_path="$(tmux -L "$socket_name" display-message -p '#{socket_path}')"
  TMUX="$socket_path,0,0" XDG_CONFIG_HOME="$HOME/.config" "$tpm/bin/install_plugins"
  tmux -L "$socket_name" kill-server
  trap - EXIT
fi

echo
if "$DRY_RUN"; then
  echo "Dry run complete; no changes made."
else
  echo "Setup steps complete. Open a new terminal, then open nvim to install its plugins."
fi
echo "Manual steps: disable macOS Control-Space, grant app permissions, and sign in to apps."
echo "See README.md for details."
