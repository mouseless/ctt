# Symbols

The tokenizer's symbols, declared once in `Bake::Symbols` and matched longest
first (`::` is never two `:`). Names, strings and comments are read separately,
and so is an order: `!` up to `{`, `}`, `;`, the next `!` or the line's end is
one `Order` token, split by `OrderParser`. Anything else is an
`unexpected character`. Meaning: [specs.md](specs.md);
placement: [bake.ebnf](bake.ebnf).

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

Grammar symbols not yet here (`^=`, `$=`, `*=`, `#(`, `$`, `@`, `~`, `+`) join
when a fixture needs them.
