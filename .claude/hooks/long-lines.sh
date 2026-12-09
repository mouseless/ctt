#!/usr/bin/env bash
# NOTE: .agents/crystal.md keeps lines within 120 columns, which crystal tool format
# doesn't check; after each edit, any longer line added to a .cr file is sent back to Claude.
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 0
found=$(
  {
    git -c safe.directory='*' diff -U0 HEAD -- '*.cr' | grep -P "^\+(?!\+\+)" | sed 's/^+//' | awk 'length > 120'
    git -c safe.directory='*' ls-files --others --exclude-standard -- '*.cr' | xargs -r -d '\n' awk 'length > 120 {print FILENAME":"FNR": "$0}'
  } 2>/dev/null | head -5
)
[ -z "$found" ] && exit 0
jq -nc --arg r "Lines within 120 columns (.agents/crystal.md); a long signature or call goes one argument per line. Wrap these: $found" \
  '{decision: "block", reason: $r}'
