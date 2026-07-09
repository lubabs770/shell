# .setup — personal Caelestia state

Backup of my Caelestia setup so a fresh machine (or a restore) is one command.

- **Shell code + tweaks** live on this branch (`local`) — the whole repo is my
  fork of `caelestia-dots/shell`, run directly from `~/.config/quickshell/caelestia`
  (the clone shadows the AUR package's QML; the package still supplies the C++ plugins).
- **`config/`** mirrors `~/.config/caelestia/` (shell.json, starship.toml, hypr
  lua configs, fish user config, per-monitor overrides).

## Install / restore

```sh
curl -fsSL https://raw.githubusercontent.com/lubabs770/shell/local/.setup/install.sh | bash
```

The script clones/updates this fork's `local` branch, backs up any existing
`~/.config/caelestia` to a timestamped `.bak`, then lays down `config/`.
Prerequisites (`quickshell-git`, `caelestia-shell`, `caelestia-cli`) are checked
but not auto-installed — grab them from the AUR if missing.

## Re-syncing this backup after local changes

```sh
cp -a ~/.config/caelestia/. ~/.config/quickshell/caelestia/.setup/config/
cd ~/.config/quickshell/caelestia
git add .setup && git commit -m "chore: update personal config backup" && git push
```
