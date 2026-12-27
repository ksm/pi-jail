#!/bin/bash
# Installs pijail for bash, zsh and fish. Safe to run again, for example after pulling changes.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
DIR="$HOME/.pijail"
BIN="$HOME/.local/bin"

if ! command -v container >/dev/null; then
  echo "Install Apple's container tool first: https://github.com/apple/container/releases"
  echo "(Needs Apple silicon and macOS 26 or later.)"
  exit 1
fi
container system status >/dev/null 2>&1 || container system start --enable-kernel-install

mkdir -p "$DIR/config" "$BIN"
cp "$HERE/container/Containerfile" "$HERE/container/start.sh" "$DIR/"
install -m 755 "$HERE/bin/pijail" "$HERE/bin/pijail-key" "$HERE/bin/pijail-look" "$HERE/bin/pijail-update" "$BIN/"

# Make sure each shell you use can find ~/.local/bin.
LINE='export PATH="$HOME/.local/bin:$PATH" # pijail'
add_line() { grep -qxF "$LINE" "$1" 2>/dev/null || printf '\n%s\n' "$LINE" >> "$1"; }
case "${SHELL:-}" in */zsh) add_line "$HOME/.zshrc" ;; *) [ ! -f "$HOME/.zshrc" ] || add_line "$HOME/.zshrc" ;; esac
if [ -f "$HOME/.bash_profile" ]; then add_line "$HOME/.bash_profile"
elif [ -f "$HOME/.profile" ]; then add_line "$HOME/.profile"
else case "${SHELL:-}" in */bash) add_line "$HOME/.bash_profile" ;; esac
fi
if [ -d "$HOME/.config/fish" ]; then
  mkdir -p "$HOME/.config/fish/conf.d"
  echo 'fish_add_path -g "$HOME/.local/bin"' > "$HOME/.config/fish/conf.d/pijail.fish"
fi

# Save a key, unless there already is one.
default="$(cat "$DIR/provider" 2>/dev/null || true)"
if [ -f "$HOME/.pi/agent/settings.json" ]; then
  found="$(sed -n 's/.*"defaultProvider"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' "$HOME/.pi/agent/settings.json" | head -n 1)"
  default="${found:-$default}"
fi
if [ -z "$default" ] || ! security find-generic-password -a "$USER" -s "pijail-$default" >/dev/null 2>&1; then
  read -r -p "Which provider do you use?${default:+ Press Enter for $default.} Type 'none' to skip: " provider
  provider="${provider:-$default}"
  if [ -n "$provider" ] && [ "$provider" != none ]; then "$BIN/pijail-key" "$provider"; fi
fi

# Building starts a helper that would keep using memory. Stop it afterwards, unless it was already on.
builder_was_on="$(container builder status --quiet 2>/dev/null || true)"
result=0
container build -t pijail -f "$DIR/Containerfile" "$DIR" || result=$?
if [ -z "$builder_was_on" ]; then container builder stop >/dev/null 2>&1 || true; fi
[ "$result" -eq 0 ] || exit "$result"

echo "Done. Open a new terminal window, cd into a project and type: pijail"
