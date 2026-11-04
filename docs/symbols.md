# Symbols

The tokenizer's symbols, declared once in `Bake::Symbols` and matched longest
first (`::` is never two `:`, `..` never two `.`, `*=` never `*` and `=`).
Names, strings, templates (``l`…` ``), custom properties (`--name`), numbers and
comments (`/* ... */`, and `//` to the line's end) are read separately, and so
are two longer tokens: an order (`!` up to `{`, `}`, `;`, the next `!`, a `//`
or the line's end, split by `OrderParser`) and inline JSON (a `{` whose first
token is a string, up to its matching `}`). Anything else is an `unexpected
character`. Meaning: [language/](language/README.md); placement:
[bake.ebnf](bake.ebnf).

| Symbol  | Token kind                    | Used for                                                                           |
| ------- | ----------------------------- | ---------------------------------------------------------------------------------- |
| `::`    | `DoubleColon`                 | a part: `data-table::columns`, `method::api-action`, `type::query`                 |
| `:`     | `Colon`                       | a pseudo-class when a name follows directly, an assignment when whitespace follows |
| `{` `}` | `LeftBrace`, `RightBrace`     | blocks                                                                             |
| `(` `)` | `LeftParen`, `RightParen`     | arguments, and the filters of an annotation, a relation or a part                  |
| `[` `]` | `LeftBracket`, `RightBracket` | field filters                                                                      |
| `;`     | `Semicolon`                   | ends a declaration                                                                 |
| `,`     | `Comma`                       | lists: selectors, setting values, arguments                                        |
| `.`     | `Dot`                         | an annotation filter: `.entity`                                                    |
| `..`    | `DotDot`                      | a relation filter: `..query`                                                       |
| `#`     | `Hash`                        | a name filter                                                                      |
| `>`     | `Greater`                     | the direct-child combinator                                                        |
| `*`     | `Star`                        | any element                                                                        |
| `&`     | `Ampersand`                   | the parent selector in nested rules                                                |
| `=`     | `Equal`                       | a field filter's value: `[name="Order"]`                                           |
| `^=`    | `PrefixEqual`                 | a field that starts with: `[name^="Get"]`                                          |
| `$=`    | `SuffixEqual`                 | a field that ends with: `[name$="Description"]`                                    |
| `*=`    | `SubstringEqual`              | a field that contains: `[name*="Total"]`                                           |
| `?`     | `Question`                    | an optional prop or slot                                                           |
| `~`     | `Tilde`                       | none yet; read so a CSS habit (`[name ~= x]`) gets a clear error                   |

Grammar symbols not yet here (`#(`) join when a fixture needs them.
