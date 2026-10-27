# Symbols

The symbols the tokenizer recognizes, declared once in `Bake::Symbols` and
matched longest first, so `::` is never read as two `:`. Names, strings and
comments are read separately; anything else is an `unexpected character` error.
For what each construct means, see [specs.md](specs.md); for where it may
appear, [bake.ebnf](bake.ebnf).

| Symbol  | Token kind                    | Used for                                                                                   |
| ------- | ----------------------------- | ------------------------------------------------------------------------------------------ |
| `::`    | `DoubleColon`                 | a slot: `data-table::columns`                                                              |
| `:`     | `Colon`                       | a kind or pseudo-class when a name follows directly, an assignment when whitespace follows |
| `{` `}` | `LeftBrace`, `RightBrace`     | blocks                                                                                     |
| `(` `)` | `LeftParen`, `RightParen`     | arguments, slot positions                                                                  |
| `[` `]` | `LeftBracket`, `RightBracket` | property filters                                                                           |
| `;`     | `Semicolon`                   | ends a declaration                                                                         |
| `,`     | `Comma`                       | selector lists, arguments                                                                  |
| `.`     | `Dot`                         | an annotation filter                                                                       |
| `#`     | `Hash`                        | a name filter                                                                              |
| `>`     | `Greater`                     | the direct-child combinator                                                                |
| `*`     | `Star`                        | any element                                                                                |
| `&`     | `Ampersand`                   | the parent selector in nested rules                                                        |
| `\|`    | `Pipe`                        | alternatives in a definition: `target: property \| parameter`                              |
| `?`     | `Question`                    | an optional prop or slot                                                                   |

Grammar symbols not listed here (`^=`, `$=`, `*=`, `#(`, `$`, `@`, `~`, `!`
orders, `+`) join the table when the first fixture needs them.
