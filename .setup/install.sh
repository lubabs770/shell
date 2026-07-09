#!/usr/bin/env bash
# Personal Caelestia restore/install.
# Clones this fork's `local` branch (shell code + tweaks) into the quickshell
# config dir and lays down the personal ~/.config/caelestia config.
#
#   curl -fsSL https://raw.githubusercontent.com/lubabs770/shell/local/.setup/install.sh | bash
#
set -euo pipefail

REPO_URL="https://github.com/lubabs770/shell.git"
BRANCH="local"
SHELL_DEST="${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/caelestia"
CAEL_CONFIG="${XDG_CONFIG_HOME:-$HOME/.config}/caelestia"

info() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }

# --- 1. shell code (this fork, `local` branch) --------------------------------
if [ -d "$SHELL_DEST/.git" ]; then
  info "Updating existing shell clone at $SHELL_DEST"
  git -C "$SHELL_DEST" fetch origin "$BRANCH"
  git -C "$SHELL_DEST" checkout "$BRANCH"
  git -C "$SHELL_DEST" pull --ff-only || warn "Could not fast-forward $BRANCH (local changes?). Leaving as-is."
else
  info "Cloning $REPO_URL ($BRANCH) -> $SHELL_DEST"
  mkdir -p "$(dirname "$SHELL_DEST")"
  git clone --branch "$BRANCH" "$REPO_URL" "$SHELL_DEST"
  # keep upstream handy for future rebases
  git -C "$SHELL_DEST" remote add upstream https://github.com/caelestia-dots/shell.git 2>/dev/null || true
fi

# --- 2. personal config -> ~/.config/caelestia --------------------------------
SRC="$SHELL_DEST/.setup/config"
if [ -d "$CAEL_CONFIG" ]; then
  BAK="$CAEL_CONFIG.bak.$(date +%Y%m%d-%H%M%S)"
  info "Backing up existing config -> $BAK"
  cp -a "$CAEL_CONFIG" "$BAK"
fi
info "Installing config into $CAEL_CONFIG"
mkdir -p "$CAEL_CONFIG"
cp -a "$SRC/." "$CAEL_CONFIG/"

# --- 3. prerequisite check (advisory only) ------------------------------------
missing=()
command -v qs        >/dev/null 2>&1 || missing+=("quickshell-git")
command -v caelestia >/dev/null 2>&1 || missing+=("caelestia-cli / caelestia-shell")
if [ "${#missing[@]}" -gt 0 ]; then
  warn "Missing prerequisites: ${missing[*]}"
  warn "Install from the AUR, e.g.:  yay -S caelestia-shell caelestia-cli"
  warn "The clone above shadows the package's QML; the package still provides the C++ plugins."
fi

info "Done. Restart the shell:  caelestia shell -d   (or  qs -c caelestia )"
