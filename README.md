# bake

Baked Rule Sheets (`.bake`): a CSS-like language for code generator conventions.
Selectors pick domain members and the components rendering them; declarations
add, edit or remove annotations, relations, slots and components.

The implementation, in Crystal, applies sheets to a JSON model and exports JSON:
the model with its annotations, or one `.page.json` per page. A run starts from
one entry sheet, `main.bake` by default, which imports the others and defines
the model, its metamodel and what to export:

```text
$ bake --help
Usage: bake [<entry>] [run] [options]
       bake [<entry>] inspect <target> [<name>] [options]
       bake [<entry>] check [options]
The entry is a sheet, or a folder with main.bake; the current folder
by default.

Every command:
        --lib DIR                    Search DIR for imports and src paths not
                                     starting with ./, ../ or /; repeats, before
                                     BAKE_LIB
        --mode development|production
                                     Production fails on warnings; dev and prod
                                     for short (default: development)
        --format text|json|yaml      Text, or one document with files, dry,
                                     diagnostics and answers; yml for yaml
                                     (default: text)
        --color auto|always|never    Style output; auto styles a terminal
                                     (default: auto)
        --agent                      Run for an agent: --format yaml --color
                                     never, unless given; see Environment
        --timings                    Print each stage's time on stderr: parse,
                                     prepare, run, write
        --functions COMMAND          Start COMMAND as the plugin serving
                                     functions (not supported yet)
        --guest                      Take functions from the parent process, as
                                     BAKE_GUEST=1 does (not supported yet)
        --timeout MS                 The plugin's limit per answer, 500 by
                                     default (not supported yet)
    -h, --help                       Show this help

run:
        --dry                        Run in full but write nothing; say what
                                     would be written

inspect:
        --why                        Each value's history on the members
                                     <target> names, or only <name>'s
        --why-not                    Why those members didn't get <name>, or
                                     every rule that misses them
        --id                         Read <target> as a full id, as headings
                                     print it, not a selector

check:
        --skip-functions             Leave function names unchecked (not
                                     supported yet)

Environment:
    BAKE_LIB                         Search paths after --lib, split like PATH
    BAKE_HYPERLINK                   How locations link, with {host}, {path},
                                     {line} and {column}
    BAKE_AGENT                       1 turns --agent on, 0 keeps it off
    AGENT                            Set by an agent, with its name: turns
                                     --agent on
    CLAUDECODE, CURSOR_AGENT, GEMINI_CLI, CODEX_SANDBOX, CLINE_ACTIVE
                                     Set by those agents: turn --agent on
    BAKE_GUEST                       1 is --guest (not supported yet)
    NO_COLOR                         Any value: no colours, as --color never
```

## Documentation

- [docs/specs.md](docs/specs.md): the language
- [docs/bake.ebnf](docs/bake.ebnf): the grammar, W3C EBNF
- [docs/cli.md](docs/cli.md): running `bake`: `run`, `check` and `inspect`
- [docs/architecture.md](docs/architecture.md): how it's built

## Development

```sh
make build                         # builds cli/bin/bake
make test                          # the specs, the /specs corpus included
cli/bin/bake                       # bakes main.bake in the current folder
cli/bin/bake app run               # or app/main.bake
make run                           # a menu of sample/ runs
```

## License

Copyright (C) 2026 Mouseless - GC Brains. [AGPL-3.0-only](LICENSE).

Running bake in a build puts no obligations on your project, and what it
generates is yours. The license applies when you change bake: share your
changes, including when users reach your changed bake over a network.
