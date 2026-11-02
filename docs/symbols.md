# Symbols

The tokenizer's symbols, declared once in `Bake::Symbols` and matched longest
first (`::` is never two `:`, `*=` never `*` and `=`). Names, strings, numbers
and comments (`/* ... */`, and `//` to the line's end) are read separately, and
so are two longer tokens: an order (`!` up to `{`, `}`, `;`, the next `!`, a
`//` or the line's end, split by `OrderParser`) and inline JSON (a `{` whose
first token is a string, up to its matching `}`).
Anything else is an `unexpected character`. Meaning:
[language/](language/README.md); placement: [bake.ebnf](bake.ebnf).

| Symbol  | Token kind                    | Used for                                                                                                |
| ------- | ----------------------------- | ------------------------------------------------------------------------------------------------------- |
| `::`    | `DoubleColon`                 | a slot: `data-table::columns`                                                                           |
| `:`     | `Colon`                       | a kind or pseudo-class when a name follows directly, an assignment when whitespace follows              |
| `{` `}` | `LeftBrace`, `RightBrace`     | blocks                                                                                                  |
| `(` `)` | `LeftParen`, `RightParen`     | arguments, slot positions                                                                               |
| `[` `]` | `LeftBracket`, `RightBracket` | property filters                                                                                        |
| `;`     | `Semicolon`                   | ends a declaration                                                                                      |
| `,`     | `Comma`                       | lists: selectors, setting values, arguments                                                             |
| `.`     | `Dot`                         | an annotation filter                                                                                    |
| `#`     | `Hash`                        | a name filter                                                                                           |
| `>`     | `Greater`                     | the direct-child combinator                                                                             |
| `*`     | `Star`                        | any element                                                                                             |
| `&`     | `Ampersand`                   | the parent selector in nested rules                                                                     |
| `=`     | `Equal`                       | a field filter's value: `[name=order]`                                                                  |
| `^=`    | `PrefixEqual`                 | a field that starts with: `[name^="Get"]`                                                               |
| `$=`    | `SuffixEqual`                 | a field that ends with: `[name$=description]`                                                           |
| `*=`    | `SubstringEqual`              | a field that contains: `[name*=total]`                                                                  |
| `?`     | `Question`                    | an optional prop or slot                                                                                |
| `$`     | `Dollar`                      | starts a `$` expression: `$type.name` (not built yet)                                                   |
| `@`     | `At`                          | an emit in a component (`@action;`), an annotation in an expression (`$member@ui-data`) (not built yet) |
| `+`     | `Plus`                        | joins values: `"a" + "b"` (not built yet)                                                               |
| `~`     | `Tilde`                       | a relation in an expression: `$type~locatable` (not built yet)                                          |

Grammar symbols not yet here (`#(`, `$`, `@`, `~`, `+`) join
when a fixture needs them.
