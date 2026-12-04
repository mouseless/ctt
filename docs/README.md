# Documentation

## Language

| File           | Answers                     | Changes                     |
| -------------- | --------------------------- | --------------------------- |
| [lang/]        | What does the language do?  | Rarely — it's the behavior  |
|                | By topic.                   | contract                    |
| [examples/]    | What do real baked features | When a feature is rewritten |
|                | look like as sheets?        |                             |
| [cttl.ebnf.md] | What is valid syntax?       | When the syntax changes     |
| [utils.md]     | What does each utility do?  | When a utility changes      |

## Tool

| File              | Answers                     | Changes                    |
| ----------------- | --------------------------- | -------------------------- |
| [tool.md]         | How is `cttt` run, and what | When an option or the      |
|                   | does it print?              | output changes             |
| [inspect.md]      | How do I read what          | When inspect's output      |
|                   | `cttt inspect` answers?     | changes                    |
| [architecture.md] | How is the implementation   | When the structure changes |
|                   | built?                      |                            |
| [speed.md]        | How will the target build   | When the speed work is     |
|                   | stay fast?                  | decided                    |

<details>
<summary><b>For agents</b>: what to read, and what not to</summary>

| Read        | File                           | For                            |
| ----------- | ------------------------------ | ------------------------------ |
| first       | [lang/agents/language.md]      | writing any sheet: what's      |
|             |                                | built, syntax too              |
| first       | [agents/tool.md]               | running cttt, and the YAML it  |
|             |                                | prints                         |
| first       | `cttt help --search <words>`   | before printing any whole      |
|             |                                | topic                          |
| when needed | [agents/inspect.md]            | a rule that doesn't do what    |
|             |                                | you expect                     |
| when needed | [lang/agents/selector.md]      | any selector beyond a type, an |
|             |                                | ID or a mark                   |
| when needed | [lang/agents/function.md]      | any call: text and list        |
|             |                                | functions, sorts, `attr()`     |
| when needed | [lang/agents/target.md]        | any `@map` or `@target` rule,  |
|             |                                | and their answers              |
| when needed | [lang/agents/examples.md]      | whole sheets, in and out: one  |
|             |                                | built, one full with the rest  |
|             |                                | commented                      |
| when needed | [lang/agents/unbuilt.md]       | what isn't built yet: targets, |
|             |                                | relations and more             |
| never       | [tool.md], [inspect.md]        | people: the same, as text      |
| never       | [lang/cttl.ebnf.md]            | the full grammar;              |
|             |                                | the first row has it short     |
| never       | [architecture.md], [speed.md]  | building cttt itself, not      |
|             |                                | using it                       |

What isn't built fails with "not supported yet", so don't plan a sheet that must
run today around it.

</details>

See [../README.md](../README.md) at the repo root for a quick start.

[lang/]: ../lang/README.md
[examples/]: ../lang/examples/README.md
[cttl.ebnf.md]: ../lang/cttl.ebnf.md
[utils.md]: utils.md
[tool.md]: tool.md
[inspect.md]: inspect.md
[architecture.md]: architecture.md
[speed.md]: speed.md
[lang/agents/language.md]: ../lang/agents/language.md
[agents/tool.md]: agents/tool.md
[agents/inspect.md]: agents/inspect.md
[lang/agents/selector.md]: ../lang/agents/selector.md
[lang/agents/function.md]: ../lang/agents/function.md
[lang/agents/target.md]: ../lang/agents/target.md
[lang/agents/examples.md]: ../lang/agents/examples.md
[lang/agents/unbuilt.md]: ../lang/agents/unbuilt.md
[lang/cttl.ebnf.md]: ../lang/cttl.ebnf.md
