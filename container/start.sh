#!/bin/bash
# Runs inside the container: picks up your Mac's Pi settings when they change, then starts Pi.
# Pi installs any extensions listed in those settings by itself.
from="${PIJAIL_CONFIG:-/pijail-config}/settings.json"
to="$HOME/.pi/agent"
mkdir -p "$to"
if [ -f "$from" ] && ! cmp -s "$from" "$to/.mac-settings.json"; then
  cp "$from" "$to/settings.json"
  cp "$from" "$to/.mac-settings.json"
fi
exec pi "$@"
