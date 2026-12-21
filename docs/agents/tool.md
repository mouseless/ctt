# Tool

```text
cttt [<entry>] [run] [--dry] [options]
cttt [<entry>] inspect <rule-kind> <selector> [--id] [--misses [<selector>]] [--limit <n>] [options]
cttt [<entry>] check [options]
cttt help [<topic>] [--search <words>]
```

- `run` (default) writes what `@export`s name; `--dry` writes nothing.
- `check`: fast, imports no trees, runs no rules. `inspect`:
  [inspect.md](inspect.md).
- `cttt help` says what to read; a topic read by section lists its sections.
  `--search` prints sections holding every word; too many print as headings:
  add a word.
- `<entry>`: a sheet, or a folder with `main.ctts`; `.` by default. A command
  word is the command: `./run` for a folder `run`.
- `--mode production` fails on warnings; `--lib <dir>` adds a search path;
  `--max-depth <n>` (1000) caps target depth; `cttt --help` lists all.

Output is one YAML document (`--format json`: JSON), keys holding a default
(`null`, empty, `false`) left out; an export writes the tree whole, an empty
list as `[]`.

```yaml
dry: true
diagnostics:
- code: no-hit
  file: main.ctts
  line: 24
  column: 3
  severity: error
  message: "'type#nothing' hits no node"
  hint: cttt inspect source main.ctts:24:3 --misses
```

`files`: written (`dry: true`: would be). `diagnostics`: `code`, `message`,
`hint` (a next step); one on several nodes shows once with `more: <n>`, unless
`--no-group-diagnostics`. `answers`: inspect's.

Exit 0: success, warnings or not in dev. 1: build error, unwritable file, or
warning in prod. 2: usage error, on stderr.

## Workflow

1. `cttt help --search <words>`, not whole topics; don't print a section you've
   read before.
2. `cttt check` after each edit; `cttt run --dry` finds the rest (`no-hit`).
3. On an error, run its `hint` before changing the sheet. Search the code
   (`cttt help --search type-mismatch`); don't guess.
4. `cttt inspect ... --misses` on each unexpected value.
