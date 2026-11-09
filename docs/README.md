# Documentation

| File                               | Answers                                          | Changes                               |
| ---------------------------------- | ------------------------------------------------ | ------------------------------------- |
| [language/](language/README.md)    | What does the language do? By topic.             | Rarely — it's the behavior contract.  |
| [examples.md](examples.md)         | What do real baked features look like as sheets? | When a feature is rewritten.          |
| [bake.ebnf](bake.ebnf)             | What is valid syntax?                            | When the syntax changes.              |
| [cli.md](cli.md)                   | How is `bake` run, and what does it print?       | When an option or the output changes. |
| [inspect.md](inspect.md)           | How do I read what `bake inspect` answers?       | When inspect's output changes.        |
| [architecture.md](architecture.md) | How is the implementation built?                 | When the structure changes.           |
| [speed.md](speed.md)               | How will the target build stay fast?             | When the speed work is decided.       |
| [plugins.md](plugins.md)           | How does a plugin serve functions?               | When the protocol changes.            |
| [packages.md](packages.md)         | How does bake ship to .NET and npm?              | When packaging is decided further.    |

<details>
<summary><b>For agents</b>: what to read, and what not to</summary>

| Read           | File                                                                                                           | For                                                                     |
| -------------- | -------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------- |
| first          | [agents/language.md](agents/language.md)                                                                       | writing any sheet: what bake runs, syntax too                           |
| first          | [agents/cli.md](agents/cli.md)                                                                                 | running bake, and the YAML it prints                                    |
| when needed    | [agents/inspect.md](agents/inspect.md)                                                                         | a rule that doesn't do what you expect                                  |
| when needed    | one topic of [language/](language/README.md)                                                                   | a detail [agents/language.md](agents/language.md) leaves out            |
| never          | [cli.md](cli.md), [inspect.md](inspect.md)                                                                     | people: the same, as text                                               |
| never, for now | [examples.md](examples.md)                                                                                     | sheets using targets bake doesn't build yet                             |
| never          | [bake.ebnf](bake.ebnf)                                                                                         | the full grammar; [agents/language.md](agents/language.md) has it short |
| never          | [architecture.md](architecture.md), [speed.md](speed.md), [plugins.md](plugins.md), [packages.md](packages.md) | building bake itself, not using it                                      |

The language's topics describe unbuilt parts too; bake says "not supported yet"
for those, so don't plan sheets around them.

</details>

See [../README.md](../README.md) at the repo root for a quick start.
