#!/usr/bin/env bash
# NOTE: page prose goes in short sentences and short paragraphs; after each edit, a paragraph
# over 4 lines in lang/ or docs/ that the edit touched is sent back to Claude.
cd "$(git rev-parse --show-toplevel 2>/dev/null || pwd)" || exit 0
found=$(
  python3 - <<'EOF' 2>/dev/null
import re
import subprocess

def git(*args):
    return subprocess.run(['git', '-c', 'safe.directory=*', *args], capture_output=True, text=True).stdout

paths = ['lang', 'docs', ':!lang/specs', ':!lang/agents', ':!docs/agents', ':!docs/speed.md']
touched = {}
for line in git('diff', '-U0', 'HEAD', '--', *paths).splitlines():
    if line.startswith('+++ '):
        name = line[6:] if line.startswith('+++ b/') else None
    elif line.startswith('@@') and name and name.endswith('.md'):
        start, _, count = re.search(r'\+(\d+)(,(\d+))?', line).groups()
        touched.setdefault(name, set()).update(range(int(start), int(start) + int(count or 1)))
for name in git('ls-files', '--others', '--exclude-standard', '--', *paths).split():
    if name.endswith('.md'):
        touched[name] = None

found = []
for name, lines in touched.items():
    fenced, block = False, []
    for number, text in enumerate(open(name).read().split('\n') + [''], 1):
        if re.sub(r'^>\s?', '', text).lstrip().startswith('```'):
            fenced = not fenced
        inner = re.sub(r'^>\s?', '', text)
        prose = not fenced and inner.strip() and not re.match(r'\s*([-*|#<]|\[!|\[[^\]]+\]:|\d+\.)', inner)
        if prose and not (block and re.match(r'\s*[-*] ', inner)):
            block.append(number)
            continue
        if len(block) > 4 and (lines is None or lines & set(block)):
            found.append('%s:%d (%d lines)' % (name, block[0], len(block)))
        block = []
print('; '.join(found[:5]))
EOF
)
[ -z "$found" ] && exit 0
jq -nc --arg r "Page prose in short sentences and short paragraphs of at most 4 lines, no bullet lists. Split these: $found" \
  '{decision: "block", reason: $r}'
