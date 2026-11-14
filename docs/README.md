# Documentation

| File                                    | Answers                     | Changes                      |
| --------------------------------------- | --------------------------- | ---------------------------- |
| [lang/](../lang/README.md)              | What does the language do?  | Rarely — it's the behavior   |
|                                         | By topic.                   | contract.                    |
| [examples/](../lang/examples/README.md) | What do real baked features | When a feature is rewritten. |
|                                         | look like as sheets?        |                              |
| [cttl.ebnf.md](../lang/cttl.ebnf.md)    | What is valid syntax?       | When the syntax changes.     |
| [cli.md](cli.md)                        | How is `cttt` run, and what | When an option or the output |
|                                         | does it print?              | changes.                     |
| [inspect.md](inspect.md)                | How do I read what          | When inspect's output        |
|                                         | `cttt inspect` answers?     | changes.                     |
| [architecture.md](architecture.md)      | How is the implementation   | When the structure changes.  |
|                                         | built?                      |                              |
| [speed.md](speed.md)                    | How will the target build   | When the speed work is       |
|                                         | stay fast?                  | decided.                     |
| [plugins.md](plugins.md)                | How does a plugin serve     | When the protocol changes.   |
|                                         | functions?                  |                              |
| [packages.md](packages.md)              | How does cttt ship to .NET  | When packaging is decided    |
|                                         | and npm?                    | further.                     |

<details>
<summary><b>For agents</b>: what to read, and what not to</summary>

| Read        | File                                                      | For                                                          |
| ----------- | --------------------------------------------------------- | ------------------------------------------------------------ |
| first       | [lang/agents/language.md](../lang/agents/language.md)     | writing any sheet: what's                                    |
|             |                                                           | built, syntax too                                            |
| first       | [agents/cli.md](agents/cli.md)                            | running cttt, and the YAML it                                |
|             |                                                           | prints                                                       |
| first       | `cttt help --search <words>`                              | before printing any whole                                    |
|             |                                                           | topic                                                        |
| when needed | [agents/inspect.md](agents/inspect.md)                    | a rule that doesn't do what                                  |
|             |                                                           | you expect                                                   |
| when needed | [lang/agents/examples.md](../lang/agents/examples.md)     | whole sheets, in and out: one                                |
|             |                                                           | built, one full with the rest                                |
|             |                                                           | commented                                                    |
| when needed | [lang/agents/unbuilt.md](../lang/agents/unbuilt.md)       | what isn't built yet: targets,                               |
|             |                                                           | functions and more                                           |
| never       | [cli.md](cli.md), [inspect.md](inspect.md)                | people: the same, as text                                    |
| never       | [cttl.ebnf.md](../lang/cttl.ebnf.md)                      | the full grammar;                                            |
|             |                                                           | [lang/agents/language.md](../lang/agents/language.md) has it |
|             |                                                           | short                                                        |
| never       | [architecture.md](architecture.md), [speed.md](speed.md), | building cttt itself, not                                    |
|             | [plugins.md](plugins.md), [packages.md](packages.md)      | using it                                                     |

What isn't built fails with "not supported yet", so don't plan a sheet that must
run today around it.

</details>

See [../README.md](../README.md) at the repo root for a quick start.
