#!/usr/bin/env bash
# Close every tab in the focused workspace except the focused one.
# Bound as a background shell command (see keys.command in config.toml) with -y.
#
#   close-other-tabs.sh [-y]   # without -y, asks y/N first

set -u
# Launched by the brew-service server, whose PATH lacks Homebrew (jq, herdr).
PATH=/opt/homebrew/bin:$PATH
command -v jq >/dev/null 2>&1 || { echo "jq not found"; sleep 2; exit 1; }

# `tab list` spans all workspaces; the focused tab tells us which one we're in.
tabs=$(herdr tab list) || exit 1
ws=$(jq -r '.result.tabs[] | select(.focused) | .workspace_id' <<<"$tabs")
[ -n "$ws" ] || { echo "no focused tab found"; sleep 2; exit 1; }

others=$(jq -r --arg ws "$ws" \
  '.result.tabs[] | select(.workspace_id == $ws and (.focused | not)) | .tab_id' <<<"$tabs")
n=$(grep -c . <<<"$others")
[ "$n" -gt 0 ] || { echo "No other tabs in this workspace."; sleep 1; exit 0; }

if [ "${1:-}" != "-y" ]; then
  printf 'Close %s other tab(s) in this workspace? [y/N] ' "$n"
  read -r -n1 ans; echo
  [ "$ans" = y ] || [ "$ans" = Y ] || exit 0
fi

while read -r id; do herdr tab close "$id" >/dev/null; done <<<"$others"
