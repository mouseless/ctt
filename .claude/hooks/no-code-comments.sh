#!/usr/bin/env bash
# NOTE: .agents/crystal.md allows no comments in code but `# TEMP` and `# NOTE`;
# after each edit, any other comment line added to a .cr file is sent back to Claude.
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 0
pattern='^\s*#(?!\{|!|\s*(TEMP|NOTE)\b)'
found=$(
  {
    git -c safe.directory='*' diff -U0 HEAD -- '*.cr' | grep -P "^\+(?!\+\+)" | sed 's/^+//' | grep -P "$pattern"
    git -c safe.directory='*' ls-files --others --exclude-standard -- '*.cr' | xargs -r -d '\n' grep -HnP "$pattern"
  } 2>/dev/null | head -5
)
[ -z "$found" ] && exit 0
jq -nc --arg r "No comments in Crystal code (.agents/crystal.md): write clean code instead; only # TEMP and # NOTE stay. Remove these: $found" \
  '{decision: "block", reason: $r}'
