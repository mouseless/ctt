# Grammar

This is the language's syntax in W3C EBNF, with the tokens last. Mermaid's
`railroad-ebnf-beta` (v11.16.0 and later) draws it as railroads. The
[language pages](README.md) cover what's checked after parsing:

- what a construct means
- which at-rule allows it
- whether a name exists
- what an attribute can hold

An optional part is written `[ ... ]`, as in ISO EBNF. W3C writes a `?` after
it instead, but mermaid reads two of those in one rule as an ISO special
sequence. Mermaid draws no character class either. So a token's class is a
quoted name, such as `"a-z"` or `"any but line end"`.

Between tokens, whitespace and comments are skipped. Whitespace matters only in
the places below, and a rule names `WS` where it's required:

- Between two compound selectors, whitespace is the descendant combinator:
  `page.query ::title` is not `page.query::title`.
- A `:` that assigns is followed by whitespace, and a `:` that starts a
  pseudo-extension never is. So `entity: auto;` is a declaration,
  `entity:auto { ... }` is a rule, and `rows:5;` is an error.
- A call's `(` follows its name with no whitespace, as CSS's function token
  does. So `attr(name)` is a call and `attr (name)` is an error. The same holds
  for `mark()`, `ref()`, `after()` and `match()`.
- A name follows `#`, `.` and `::` with no whitespace, as in CSS. So
  `class#order` is an ID selector and `class# order` is an error. The same
  holds for `*` and `:*` before a family's name: `*panel` is a family, and
  `* panel` a `panel` below any node.

```mermaid
railroad-ebnf-beta
title "Grammar"

/* These comments are context for agents, not for people: mermaid draws none of
   them. People learn the language from the spec pages and the docs, where each
   construct is explained. */

/* Sheet */

/* Every statement is an at-rule at the top level only, as in CSS. Any other
   AT-KEYWORD parses and its block is skipped. It's a build error with a "did
   you mean" hint, not a syntax error. */
sheet           ::= ( require | config | layer | import | schema | tree | rules
                    | export | other )* ;
other           ::= AT-KEYWORD PRELUDE ( ";" | block ) ;
require         ::= "@require" path ";" ;
/* A path is relative to the sheet (`./`, `../`) or absolute (`/`). A path
   with neither is searched for, as @import's and src paths are. `*` and `**`
   glob files and folders. */
path            ::= STRING ;

/* Settings and custom attributes. A custom attribute here is set for every
   node. Every setting ends with ';', the last one too. Commas separate a
   custom attribute's values. `!default` sets one only if no sheet has set it
   yet. */
config          ::= "@config" "{" ( setting ";" )* "}" ;
/* A setting's NAME is source-id, target-id or out-dir. Any other parses, and
   it's a build error with a "did you mean" hint, not a syntax error. Its value
   parses as any item. Whether it's a string is checked later, as for a
   declaration. */
setting         ::= ( NAME ":" WS item | CUSTOM-NAME ":" WS custom-values ) [ DEFAULT ] ;
/* JSON stands alone, never in a list. `empty` is an empty list and `none`
   clears it. `var()` takes another one's value. A STRING and a literal side by
   side are a hash entry. Anything else is a syntax error, since @config has no
   node. */
custom-values   ::= literal ( "," literal )* | STRING literal ( "," STRING literal )* | "empty"
                  | "none" | var | json ;

/* An entry's index is a position. */
layer           ::= "@layer" "{" ( axis entries )* "}" ;
axis            ::= "tier" | "level" ;
entries         ::= "{" ( NAME "{" [ index ] "}" )* "}" ;
index           ::= "index" ":" WS position ";" ;
/* A place in a list, for an entry's index or with(). It's first, last, or
   after() or before() an item the list holds. A number counts from 1, and one
   past the end means last. */
position        ::= "first" | "last" | ( "after" | "before" ) "(" value ")" | INDEX ;

/* Trees */

/* @import and @export take the tree as a prelude, as in
   `@import source { ... }`. Or they take it as inner blocks, as in
   `@import { source { ... } target { ... } }`. A single entry has a one-line
   form without braces and colon:
   `@import source schema "./source.schema.json";`. */
import          ::= "@import" ( tree-name imports | "{" ( tree-name imports )* "}" ) ;
tree-name       ::= "source" | "target" ;
imports         ::= file-kind files file-end | "{" ( file-kind ":" WS files file-end )* "}" ;
file-kind       ::= "schema" | "tree" ;
files           ::= path ( "," path )* ;
/* A placement goes only after a tree's files and places each file it reads.
   `match(n)` gives the key: the nth wildcard's match. `content()` gives the
   file. */
file-end        ::= ";" | placement ;
placement       ::= "{" ( NAME ":" WS placed )* "}" ;
placed          ::= [ match ] ( "content" "(" ")" ";" | placement ) ;
match           ::= "match" "(" NUMBER ")" ;

/* @export writes a schema to a path or with options. It writes a tree to a
   path, or by rules that give `file`. Its paths are inside @config's out-dir.
   They take no `.`, `..`, leading `/` or glob. */
export          ::= "@export" ( tree-name exports | "{" ( tree-name exports )* "}" ) ;
exports         ::= file-kind out-path ";" | "schema" options | "tree" tree-rules
                  | "{" export-entry* "}" ;
export-entry    ::= file-kind ":" WS out-path ";" | "schema" options | "tree" tree-rules ;
/* file and dialect. */
options         ::= "{" declaration* "}" ;
tree-rules      ::= "{" rule* "}" ;
out-path        ::= STRING ;

/* A tree's data, as JSON only. */
tree            ::= ( "@source" | "@target" ) "tree" JSON-OBJECT ;

/* Schema */

/* A schema in place, in block syntax. */
schema          ::= ( "@source" | "@target" ) "schema" top-block ;
/* Only a schema's top level declares families. */
top-block       ::= "{" ( attribute | node-type | family )* "}" ;
schema-block    ::= "{" ( attribute | node-type )* "}" ;
/* A node type is a block of its attributes. One written inside another
   belongs to it, and rules name it after both: `column` inside `data-table` is
   `data-table--column`. A bare name such as `number;` adds nothing. It takes
   the kind its name has elsewhere. Otherwise it's an empty node type, inline
   inside another's block. */
node-type       ::= NAME ( schema-block | ";" ) ;
/* A family is a set of node types. A node type defined in it keeps its own
   name. A bare name is a node type defined elsewhere, or another family whose
   members count too. Families and node types share one namespace. */
family          ::= NAME "family" ( "{" node-type* "}" | ";" ) ;
/* A question mark after the type makes it optional. An attribute's NAME joins
   its words with `-` only, wherever it's named. `--` is kept to separate a
   nested node type's name. */
attribute       ::= NAME ":" WS ( attribute-type [ "?" | collection ]
                    | defaults [ collection ] ) ";" ;
/* `*` makes a list, `+` a list the export writes as its item itself when it
   holds exactly one, `#` a hash. */
collection      ::= "*" | "+" | "#" ;
/* `a | b` is a union. A literal is a default, and it types the attribute.
   So it stands alone, never in a union, which takes no default. A fixed
   value in a union is an enum's name: `number | enum(unset)`. A ref and a
   relation stand alone too. `any` takes any value: a string, a number, a
   boolean or JSON, never a node. In a union it stands beside node types and
   families alone. */
attribute-type  ::= literal | cross-link | "any" | union ;
/* One member alone is that type, as `string`. A NAME is a node type or a
   family, alone or beside values: `data-table | data-panel`, `string | label`,
   `json | data`. A family holds its members, so beside one of them, beside
   `node` or beside a family sharing a member, it's a type twice. A mark is
   the source's alone. */
union           ::= union-member ( "|" union-member )* ;
union-member    ::= primitive | "json" | enum | mark | NAME | "node" | "any" ;
/* Names, as CSS writes keywords. A rule gives one bare: `severity: high;`. */
enum            ::= "enum" "(" NAME ( "," NAME )* ")" ;
/* Only configured, never built. */
primitive       ::= "string" | "number" | "integer" | "boolean" ;
literal         ::= STRING | NUMBER | "true" | "false" ;
/* A collection's default, as a rule writes it. Several literals are a list's
   and entries are a hash's. The first literal types the items. */
defaults        ::= literal ( "," literal )+ | STRING literal ( "," STRING literal )* ;
/* Built: a mark, a node type's NAME for a child node, or `node` for a child
   node of any type. */
extension       ::= mark | NAME | "node" ;
/* A mark holds a primitive, an enum, JSON or `any`, and `mark` alone is
   `mark(true)`. A literal is its default and types it, as in `mark(false)` or
   `mark("x")`.
   Several literals are a collection's default, so a `?` after them is a
   syntax error. */
mark            ::= "mark"
                    [ "(" ( primitive | "json" | "any" | enum | literal | defaults ) ")" ] ;
cross-link      ::= ref | rel ;
/* A reference names the far end's node type, a family, or `node`. */
ref             ::= "ref" "(" ( NAME | "node" ) ")" ;
/* A relation names its role and the far end's node type, a family or `node`.
   `opposite(attribute, role)` right after it names its way back. The
   multiplier comes last. A far end that's a family or `node` takes no
   `opposite()`. */
rel             ::= "rel" "(" ( NAME | "node" ) role ")" [ opposite ] ;
opposite        ::= "opposite" "(" NAME role ")" ;
role            ::= [ "," NAME ] ;

/* Rules */

/* @source, @map and @target hold their tree's rules. An order after the
   at-rule covers every rule inside: `@source !derived { ... }`. `!optional`
   and `!allow-` go before the order. `!optional` lets the rules it covers
   miss. `!allow-` silences one code for them: a warning a rule raises, or
   no-hit, unknown-attribute or nothing-built. Both cover rules as an order
   does. */
rules           ::= ( "@source" | "@map" | "@target" ) allow* [ order ] "{" rule* "}" ;
rule            ::= selector-list allow* [ order ] ( block | error ) ;
allow           ::= OPTIONAL | ALLOW ;
/* A declaration ends with ';', the last one in a block too:
   `{ entity: auto; }`. Only a node needs none, as it ends with '}':
   `ui-data: { ... }`. A ';' after a '}' or another ';' is an empty
   declaration, and it's skipped. */
block           ::= "{" ( declaration | rule | ";" )* "}" ;

/* Fails the build on every node the rule matches, with its text as the
   message. It fails once every rule of its pass has run. It stands alone in
   its block, with no ';', in a rule of @source or @target. */
error           ::= "{" "error" STRING "}" ;

/* An order's parts are a tier, a level and an offset, in that order. Each is
   optional, but one is needed: `!derived override max-5`, `!+10`. A global
   order takes an anchor: `!global absolutemin`, `!global max-5`. Tier and
   level names are built in (main, base) or come from @layer. `!default` is
   DEFAULT, `!optional` is OPTIONAL and `!allow-` is ALLOW. None is an
   order. */
order           ::= "!" ( "global" ANCHORED | NAME [ NAME ] [ OFFSET ] | OFFSET ) ;

/* A custom attribute such as `--page-name: attr(id);` is for `var()` in the
   rules below. It's never exported. `!default` gives a value only where the
   attribute has none. A keyed write checks it by key. */
/* After a last node's block, the ';' can be left out. */
declaration     ::= NAME ":" WS
                    ( ( values | entries ) [ DEFAULT ] [ order ] ";"
                    | ( nodes | union-items ) [ order ] [ ";" ] )
                  | custom-attribute ;
/* A list or a hash of a union holding a node type takes values and nodes
   side by side: `"a", "main" label { ... }`. Each item has its own
   `!default` after it. `"main"` alone is a text, never a node's
   key. A node names its type. */
union-items     ::= union-item ( "," union-item )* ;
union-item      ::= ( listed | key listed ) [ DEFAULT ] | node ;
/* A custom attribute holds a value, a list, entries or JSON, never a node. */
custom-attribute ::= CUSTOM-NAME ":" WS ( values | entries ) [ DEFAULT ] [ order ] ";" ;
/* A hash's entries. Each is a key, then its value: `"page-title" "Order"`.
   An entry adds its key or renews it, and the hash keeps the others. */
entries         ::= entry ( "," entry )* ;
entry           ::= key ( item | call ) ;
nodes           ::= node ( "," node )* ;
/* A node is built, then configured by its block. `{ ... }` goes in an
   attribute that names its type, and `data-table { ... }` in one that allows
   any. `{ ... }` builds it empty, and `auto { ... }` with its defaults, as
   `auto` does. `auto` before a type builds that type with its defaults, in an
   attribute that allows several: `auto request { ... }`, `auto request;`. A key
   goes first and gives the node its ID, as a `Map` entry's key
   does: `"new" { ... }`, `"main" badge;`. The key is text or a call that gives
   text. A call that gives several texts makes an entry for each. A key alone
   (`"new"`) or a type alone (`tag`) parses as a value. A child node's
   attribute reads it as an empty node. `!default` goes after the node,
   before ',' or ';'. `!default` builds the node only where the
   list lacks its key. A node with no key is built only where the attribute
   has none. An order before '{' covers only the block. */
node            ::= [ key ] [ "auto" ] [ NAME ] [ order ] block [ DEFAULT ]
                  | key [ [ "auto" ] NAME ] [ DEFAULT ]
                  | [ "auto" ] NAME [ DEFAULT ] ;
key             ::= STRING | call ;

/* Selectors */

/* As in CSS, a selector list holds complex selectors. A complex selector is
   compound selectors joined by combinators. A compound selector is a type
   selector and its subtype selectors. */
selector-list   ::= complex-selector ( "," complex-selector )* ;
/* A selector inside `select()`, `:has()`, `:source-has()` or a nested rule is
   relative. No combinator or a space walks descendants, and `>` steps to a
   child. A first compound selector of only `::x` is the starting node's own
   attribute. */
complex-selector ::= [ ">" ] compound-selector ( combinator compound-selector )* ;
/* `>` steps into a child, and a space walks descendants. `~` reaches later
   siblings. `->` crosses a ref, a relation or the parent. It follows a
   compound selector ending in `::x`, the attribute it crosses. */
combinator      ::= WS | [ WS ] ( ">" | "->" | "~" ) [ WS ] ;

/* A compound selector is never empty. Its type selector is a NAME for a node
   type, never a family, and `cttl` names the root node's type. A type
   selector left out is `*`, the universal selector. `&` stands in one
   compound selector of a complex selector at most. */
compound-selector ::= ( ( NAME | "*" | "cttl" ) [ "&" ] | "&" ) subtype-selector* [ pseudo-node ]
                    | subtype-selector+ [ pseudo-node ]
                    | pseudo-node ;

/* The extension selector `.x` is `[x]`, for a mark, a child node, a ref, the
   parent or a role. `..x` is `:rel(x)`. `.x(subtype-selectors)` is
   `[x subtype-selectors]`. It matches where a child node, one item of a list
   or the node a ref points at passes every one of its subtype selectors.
   Every short selector has a long form as a pseudo-extension. `[x ...]` and
   `.x` are `:attr(x ...)`, and `..x` is `:rel(x)`. `*x` is `:family(x)`, a
   node whose type is a member of family `x`, a member family's included. It
   reads a target node's own type, as a type selector does. `:*x` is
   `:source-family(x)`, which reads a target node's source, and `:*` alone is
   `:source-type(*)`, any source type. A rule on `*x` is checked as the list
   of its members. */
subtype-selector ::= "#" NAME | "#(" value ")" | "." NAME [ "(" subtype-selectors ")" ]
                    | ".." NAME | "[" attribute-selector "]" | "*" NAME | ":*" [ NAME ]
                    | pseudo-extension ;
subtype-selectors ::= subtype-selector+ ;

/* An attribute compared to a value, or an attribute that holds a node. That
   node is selected as one, brackets included: `[property-type[is-enum]]`. Its
   subtype selectors test the node in any order, as a compound selector's do.
   So `[a.b]` is `[a[b]]`, and `[a.b#x]` is `[a#x.b]`. */
attribute-selector ::= NAME [ attr-matcher operand | subtype-selectors ] ;
attr-matcher    ::= "=" | "^=" | "$=" | "*=" | "~=" | "<" | "<=" | ">" | ">=" ;
/* Text is always a STRING. A bare NAME is an enum's name, on an enum
   attribute: `[severity=high]`. On any other it's unquoted text. A call
   computes the operand from the node being tested, as `#( value )` does an
   ID. `none` and `empty` match what an attribute lacks. */
operand         ::= STRING | NUMBER | NAME | "true" | "false" | "none" | "empty" | call ;

/* Which argument a pseudo-extension takes depends on its name:
     :has, :is, :not, :source-is,
     :source-not, :source-has           selector-list
     :some, :every                      a value, the list, then `,` and
                                        subtype-selectors, tested on the
                                        node per item
     :attr                              attribute-selector, spaces allowed
     :rel                               NAME, read as a selector-list
     :source-type                       NAME, or `*` for any source type
     :family, :source-family            NAME, a family's
     :nth-child, :nth-last-child        NUMBER, then `of` and a selector-list,
                                        optional
     :first-child, :last-child,
     :only-child, :root, :scope,
     a node type's name                 none
   A node type's name is short for `:source-type(NAME)`, on a target node
   only. A family's name there is an error, as `:*NAME` names it. A
   pseudo-extension of the language's own wins over it, so
   `:source-type(root)` reaches a node type named `root`. A complex selector
   inside `:is()`, `:not()`, `:source-is()` or `:source-not()` ends at the
   node, as in CSS. Its ancestors lead down to it, and it never ends at a
   pseudo-node. On a target, the first two match the target's own ancestors,
   and the last two its source's. */
pseudo-extension ::= ":" NAME [ "(" pseudo-argument ")" ] ;
pseudo-argument ::= selector-list | attribute-selector | value "," subtype-selectors
                    | NUMBER [ "of" selector-list ] ;

/* An attribute itself. It stands alone only for `content`, an export's
   `file` or a list's positions. The parentheses keep the positions whose node
   matches. */
pseudo-node     ::= "::" NAME [ "(" subtype-selectors ")" ] ;

/* Values */

/* `auto`, `none` and `empty` stand alone. A list's items are strings,
   numbers and other names, `true` and `false` among them, and calls. A call
   gives its value in its place, a list spreading its items. append(),
   insert(), move(), remove() and sort() change a list, so they stand alone
   too: among items they're a syntax error. `auto` goes only to a
   declaration. In a call it means nothing, so it's a syntax error. */
values          ::= value | "auto" | listed ( "," listed )+ ;
value           ::= item | "none" | "empty" | call ;
listed          ::= item | call ;
/* A NAME but `auto`, `none` and `empty`, which stand alone. */
item            ::= STRING | NUMBER | NAME ;

/* Calls are prefix: `title(attr(id))`. Two texts side by side are a hash
   entry, never joined. `concat()` or `join()` joins them.
   Most calls take values. Those that take anything else have their own rule:
     select()     selectors
     append()     items and calls, as a list takes them
     insert()     where they go, then items and calls, as a list takes them
     remove()     items and calls, as a list takes them; `#` and `select()`
                  take out nodes and entries too
     move()       a value by text, or a node or entry by `#`, then where it
                  goes
     attr()       an attribute's name, then `of` a node, then a fallback; a
                  `none` fallback is the same as none
     json()       a JSON value, or a call
   Any other NAME parses as a call. It's a build error with a "did you mean"
   hint, not a syntax error.
   A function's rule shows the arguments it takes. Too many or too few still
   parse, and fail as `call-failed`. */
call            ::= append | attr | boolean | content | current | enum-of | insert | item-of | json | key-of | move
                  | number
                  | remove | scope
                  | select | sort | source-var | string | value-of | var
                  | article | camel | constant | kebab | lower | pascal | plural
                  | replace | replace-all | sentence | singular | snake | split | to-title
                  | upper | without-words | words
                  | concat | distinct | first | join | keys | last | nth | range
                  | to-sorted | with | without
                  | NAME "(" [ value ( "," value )* ] ")" ;
append          ::= "append" "(" listed ( "," listed )* ")" ;
attr            ::= "attr" "(" NAME [ "of" value ] [ "," value ] ")" ;
/* `boolean()` reads a text as a boolean, as a sheet writes one. A text never
   is by itself. */
boolean         ::= "boolean" "(" value ")" ;
/* `content()` reads what a rule reads from: a target's source, a source's own
   place, or an import's file. */
content         ::= "content" "(" ")" ;
/* `current()` gives the rule's node. Given a value, it reads the value
   there. */
current         ::= "current" "(" [ value ] ")" ;
/* `enum()` reads a text as an enum's name, in any case, as `kebab()`
   converts it. A text never is one by itself. */
enum-of         ::= "enum" "(" value ")" ;
/* `insert()` puts items at a position, as `append()` adds them at the
   end. */
insert          ::= "insert" "(" place "," listed ( "," listed )* ")" ;
/* `item()` reads the item a `sort()` or `to-sorted()` key is on, or the one
   `:some()` and `:every()` test the node for. */
item-of         ::= "item" "(" ")" ;
/* `json()` gives any JSON value, or a call's value as JSON. The JSON is
   strict and read by a JSON parser. */
json            ::= "json" "(" ( JSON-VALUE | call ) ")" ;
/* `key()` reads a hash entry's key or a node's ID. */
key-of          ::= "key" "(" value ")" ;
/* `move()` takes the places a position takes, and names an item the same
   way. */
move            ::= "move" "(" id "," place ")" ;
/* A list's value, or a node by its ID or an entry by its key, by `#` as a
   selector finds it: `#get-drafts`. A call's values, a `select()`'s finds
   too, move together. */
id              ::= listed | "#" NAME ;
/* A position whose after() or before() names an item as an id does, for
   insert() and move(). */
place           ::= "first" | "last" | ( "after" | "before" ) "(" id ")" | INDEX ;
/* `number()` reads a text as a number, as a sheet writes one. A text never
   is by itself. */
number          ::= "number" "(" value ")" ;
remove          ::= "remove" "(" removed ( "," removed )* ")" ;
removed         ::= listed | "#" NAME ;
/* `scope()` gives the node at `:scope`. Given a value, it reads the value
   there. */
scope           ::= "scope" "(" [ value ] ")" ;
select          ::= "select" "(" selector-list ")" ;
/* `sort(key)` reads the key per item, and `item()` gives the item. */
sort            ::= "sort" "(" value ")" ;
/* `source-var(--name)` reads a source's custom attribute, as `var()` reads
   one in a source rule. */
source-var      ::= "source-var" "(" CUSTOM-NAME ")" ;
/* `string()` gives a number or a boolean as text. Neither is by itself. */
string          ::= "string" "(" value ")" ;
/* `value()` reads a hash entry's value or the node itself. */
value-of        ::= "value" "(" value ")" ;
/* `var(--name)` reads a custom attribute, as CSS does. */
var             ::= "var" "(" CUSTOM-NAME ")" ;

/* Text functions */

article         ::= "article" "(" value ")" ;
camel           ::= "camel" "(" value ")" ;
constant        ::= "constant" "(" value ")" ;
kebab           ::= "kebab" "(" value ")" ;
lower           ::= "lower" "(" value ")" ;
pascal          ::= "pascal" "(" value ")" ;
plural          ::= "plural" "(" value ")" ;
replace         ::= "replace" "(" value "," value "," value ")" ;
replace-all     ::= "replace-all" "(" value "," value "," value ")" ;
sentence        ::= "sentence" "(" value ")" ;
singular        ::= "singular" "(" value ")" ;
snake           ::= "snake" "(" value ")" ;
split           ::= "split" "(" value "," value ")" ;
to-title        ::= "title" "(" value ")" ;
upper           ::= "upper" "(" value ")" ;
without-words   ::= "without-words" "(" value ( "," value )+ ")" ;
words           ::= "words" "(" value ")" ;

/* List functions */

concat          ::= "concat" "(" value ( "," value )* ")" ;
distinct        ::= "distinct" "(" value ")" ;
first           ::= "first" "(" value [ "," value ] ")" ;
join            ::= "join" "(" value [ "," value ] ")" ;
keys            ::= "keys" "(" value ")" ;
last            ::= "last" "(" value [ "," value ] ")" ;
nth             ::= "nth" "(" value "," value ")" ;
range           ::= "range" "(" value "," value ")" ;
/* `to-sorted(list, key)` reads the key per item, and `item()` gives the
   item. */
to-sorted       ::= "to-sorted" "(" value "," value ")" ;
with            ::= "with" "(" value "," position "," value ")" ;
without         ::= "without" "(" value ( "," value )+ ")" ;
/* Tokens */

/* Every word starts with a letter: `order-v2`, `data-table--column`.
   A backslash makes the next character part of a name, as in CSS:
   `order\.line`. Backticks write a name exactly as the tree does, and it's
   never a keyword: `` `OrderLine` ``, `` `List<T>` ``. A backtick inside is
   doubled. */
NAME            ::= ( "a-z" | ESCAPED ) ( "a-z0-9" | ESCAPED )*
                    ( ( "-" | "--" ) ( "a-z" | ESCAPED ) ( "a-z0-9" | ESCAPED )* )*
                  | "`" ( "any but backtick or line end" | "``" )+ "`" ;
ESCAPED         ::= "backslash" "any but line end" ;
/* A custom attribute, as in CSS: `--base-namespace`. */
CUSTOM-NAME     ::= "--" NAME ;
STRING          ::= '"' ( "any but double quote or backslash" | "backslash" "any but line end" )* '"' ;
NUMBER          ::= [ "-" ] "0-9"+ [ "." "0-9"+ ] ;
/* A whole number from 1. */
INDEX           ::= "1-9" "0-9"* ;
COMMENT         ::= "/" "*" ( "any but star" | "*"+ "any but star or slash" )* "*"+ "/"
                  | "//" "any but line end"* ;
WS              ::= ( "space, tab or line end" | COMMENT )+ ;
DEFAULT         ::= "!default" ;
OPTIONAL        ::= "!optional" ;
ALLOW           ::= "!allow-" NAME ;

/* An at-keyword is one token, as in CSS: `@source`, never `@` and a name. */
AT-KEYWORD      ::= "@" NAME ;

/* Strict JSON, per RFC 8259, read by a JSON parser. */
JSON-OBJECT     ::= "{" [ STRING ":" JSON-VALUE ( "," STRING ":" JSON-VALUE )* ] "}" ;
JSON-ARRAY      ::= "[" [ JSON-VALUE ( "," JSON-VALUE )* ] "]" ;
JSON-VALUE      ::= JSON-OBJECT | JSON-ARRAY | STRING | NUMBER | "true" | "false" | "null" ;

/* An anchor with its shift is one token. `max-5` is max minus 5 and never a
   name, since the words are reserved. An offset past its level's bounds
   (`absolutemin-5`, `min-11`, `max+11`, `absolutemax+5`) is an error. */
OFFSET          ::= ANCHORED | SHIFT ;
ANCHORED        ::= ( "min" | "max" | "absolutemin" | "absolutemax" ) [ SHIFT ] ;
SHIFT           ::= ( "+" | "-" ) "0-9"+ ;
/* What an unknown at-rule holds before its ';' or block. */
PRELUDE         ::= "any but ; or {"* ;
```
