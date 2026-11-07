# Symbols

The tokenizer's symbols, declared once in `Bake::Symbols` and matched longest
first (`::` is never two `:`, `..` never two `.`, `->` never `-` and `>`, `*=`
never `*` and `=`). Names, at-keywords (`@source`), strings, custom properties
(`--name`), numbers and comments (`/* ... */`, and `//` to the line's end) are
read separately, and so are two longer tokens: an order (`!` up to `{`, `}`,
`;`, the next `!`, a `//` or the line's end, split by `OrderParser`) and inline
JSON (a `{` whose first token is a string, up to its matching `}`). Anything
else is an `unexpected character`. Meaning: [language/](language/README.md);
placement: [bake.ebnf](bake.ebnf).

| Symbol  | Token kind                    | Used for                                                                           |
| ------- | ----------------------------- | ---------------------------------------------------------------------------------- |
| `::`    | `DoubleColon`                 | an attribute itself: `data-table::columns`, `type::locates`                        |
| `:`     | `Colon`                       | a pseudo-class when a name follows directly, an assignment when whitespace follows |
| `{` `}` | `LeftBrace`, `RightBrace`     | blocks, and a node: `ui-data: { ... }`                                             |
| `(` `)` | `LeftParen`, `RightParen`     | arguments, and the filters of a pseudo-class or an attribute's positions           |
| `[` `]` | `LeftBracket`, `RightBracket` | attribute filters                                                                  |
| `;`     | `Semicolon`                   | ends a declaration                                                                 |
| `,`     | `Comma`                       | lists: selectors, values, arguments                                                |
| `.`     | `Dot`                         | a mark or child node filter, `.entity`; an attribute of one, `[ui-data.visible]`   |
| `..`    | `DotDot`                      | a relation filter: `..label`                                                       |
| `#`     | `Hash`                        | a name filter                                                                      |
| `>`     | `Greater`                     | steps into a child                                                                 |
| `->`    | `Arrow`                       | crosses a ref or a relation                                                        |
| `~`     | `Tilde`                       | reaches later siblings                                                             |
| `*`     | `Star`                        | any element, any key in a schema, and a list attribute: `page*`                    |
| `&`     | `Ampersand`                   | the parent rule's node                                                             |
| `\|`    | `Pipe`                        | an enum's values: `primary \| danger`                                              |
| `=`     | `Equal`                       | an attribute filter's value: `[name="Order"]`                                      |
| `^=`    | `PrefixEqual`                 | an attribute that starts with: `[name^="Get"]`                                     |
| `$=`    | `SuffixEqual`                 | an attribute that ends with: `[name$="Description"]`                               |
| `*=`    | `SubstringEqual`              | an attribute that contains: `[name*="Total"]`                                      |
| `?`     | `Question`                    | an optional attribute                                                              |

Not read yet: `->` and `|`. Grammar symbols not yet here (`#(`) join when a
fixture needs them.
