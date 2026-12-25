#!/bin/bash
# close.sh <run> <item> closes an item both camps are through with, as 01:
# commits each folder, keeps the rulist's sheets as they are, counts the scores,
# draws the scoreboard, and tells whether an agent looked where it shouldn't.
# .record/agents.json names each agent's transcript.
set -euo pipefail
cd "$(dirname "$0")"

run=".work/${1:-}"
item="$run/product/items/${2:-}.md"
[ -f "$item" ] || { echo "usage: close.sh <run> <item>" >&2; exit 2; }

title=$(sed -n 's/^# //p' "$item" | head -1)
for part in backend product a b; do
  # all but what Claude Code's sandbox may leave in a folder
  git -C "$run/$part" add -A -- . ':!.claude' ':!.mcp.json'
  git -C "$run/$part" -c user.name=dev -c user.email=dev@localhost commit -q --allow-empty -m "$title"
done
for camp in a b; do
  [ ! -d "$run/$camp/sheets" ] || cp -r "$run/$camp/sheets" "$run/.record/$2-sheets"
done

.node/bin/node score.mjs "$run"
.node/bin/node scoreboard.mjs "$run"
.node/bin/node trace.mjs "$run"
