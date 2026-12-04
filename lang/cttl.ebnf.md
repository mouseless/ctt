# Grammar

The language's syntax, in W3C EBNF, drawn as railroads by mermaid's
`railroad-ebnf-beta` (v11.16.0 and later), the tokens last. What a construct
means, which at-rule allows it, whether a name exists and what an attribute can
hold live in the language pages ([lang/](README.md)) and are checked after
parsing.

An optional part is written `[ ... ]`, as ISO EBNF writes it, where W3C writes a
`?` after it: mermaid reads two of those in one rule as an ISO special sequence.
A token's character class is a quoted name, such as `"a-z"` or
`"any but line end"`, as mermaid draws no class.

Between tokens, whitespace and comments are skipped, except where a rule names
`WS`, in two places, before a call's `(`, and after a selector's marker:

- Between two compound selectors, whitespace is the descendant combinator:
  `page.query ::title` is not `page.query::title`.
- A `:` that assigns is followed by whitespace; a `:` that starts a
  pseudo-extension never is. `entity: auto;` is a declaration,
  `entity:auto { ... }` a rule, and `rows:5;` an error.
- A call's `(` follows its name with no whitespace, as CSS's function token
  does: `attr(name)` is a call, and `attr (name)` an error, `mark()`, `ref()`,
  `after()` and `match()` too.
- A name follows `#`, `.` and `::` with no whitespace, as in CSS: `class#order`
  is an ID selector, and `class# order` an error.

```mermaid
railroad-ebnf-beta
title "Grammar"

/* Sheet */

/* Every statement is an at-rule, as in CSS, at the top level only. Any other
   AT-KEYWORD parses, its block skipped, and is a build error with a "did you
   mean" hint, not a syntax error. */
sheet           ::= ( require | config | layer | import | schema | tree | rules
                    | export | other )* ;
other           ::= AT-KEYWORD PRELUDE ( ";" | block ) ;
require         ::= "@require" path ";" ;
/* A path is relative to the sheet (`./`, `../`) or absolute (`/`); with
   neither, it's searched for, as @import's and src paths are. `*` and `**`
   glob files and folders. */
path            ::= STRING ;

/* Settings and custom attributes, the latter set for every node. Every
   setting ends with ';', the last one too; commas separate a custom
   property's values, and `!default` sets one only if no sheet has. */
config          ::= "@config" "{" ( setting ";" )* "}" ;
/* A setting's NAME is source-id, target-id or out-dir; any other parses, and
   is a build error with a "did you mean" hint, not a syntax error. Its value
   parses as any item, a string checked later, as a declaration's is. */
setting         ::= ( NAME ":" WS item | CUSTOM-NAME ":" WS custom-values ) [ DEFAULT ] ;
/* JSON stands alone, never in a list; `empty` is an empty list, `none` clears
   it, `var()` takes another one's value; a STRING and a literal side by side
   are a hash entry. Anything else is a syntax error: @config has no node. */
custom-values   ::= literal ( "," literal )* | STRING literal ( "," STRING literal )* | "empty"
                  | "none" | var | JSON-OBJECT | JSON-ARRAY ;

/* An entry's index is a position. */
layer           ::= "@layer" "{" ( axis entries )* "}" ;
axis            ::= "tier" | "level" ;
entries         ::= "{" ( NAME "{" [ index ] "}" )* "}" ;
index           ::= "index" ":" WS position ";" ;
/* A place in a list: first, last, after() or before() an item it holds, or a
   number, counting from 1, past the end last; an entry's index or insert()'s. */
position        ::= "first" | "last" | ( "after" | "before" ) "(" value ")" | INDEX ;

/* Trees */

/* @import and @export take the tree as a prelude, `@import source { ... }`,
   or as inner blocks, `@import { source { ... } target { ... } }`. A single
   entry has a one-line form, its braces and colon dropped:
   `@import source schema "./source.schema.json";`. */
import          ::= "@import" ( tree-name imports | "{" ( tree-name imports )* "}" ) ;
tree-name       ::= "source" | "target" ;
imports         ::= file-kind files file-end | "{" ( file-kind ":" WS files file-end )* "}" ;
file-kind       ::= "schema" | "tree" ;
files           ::= path ( "," path )* ;
/* A placement goes only after a tree's files: it places each file it reads,
   `match(n)` the key, the nth wildcard's match, and `content()` the file. */
file-end        ::= ";" | placement ;
placement       ::= "{" ( NAME ":" WS placed )* "}" ;
placed          ::= [ match ] ( "content" "(" ")" ";" | placement ) ;
match           ::= "match" "(" NUMBER ")" ;

/* @export writes a schema to a path or with options, and a tree to a path
   or by rules giving `file`; its paths are inside @config's out-dir, with no
   `.`, `..`, leading `/` or glob. */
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

/* A schema in place: block syntax, or JSON Schema when the first token is a
   STRING, the whole block then JSON. */
schema          ::= ( "@source" | "@target" ) "schema" ( top-block | JSON-OBJECT ) ;
/* Only a schema's top level declares families. */
top-block       ::= "{" ( attribute | node-type | family )* "}" ;
schema-block    ::= "{" ( attribute | node-type )* "}" ;
/* A node type is a block of its attributes; one written inside another
   belongs to it, and rules name it after both: `column` inside `data-table` is
   `data-table--column`. A bare name, `number;`, adds nothing: it takes the
   kind its name has elsewhere, else it's an empty node type, inline inside
   another's block. */
node-type       ::= NAME ( schema-block | ";" ) ;
/* A family is a set of node types: one defined in it keeps its own name, and
   a bare name is a node type defined elsewhere or another family, whose
   members count too. Families and node types share one namespace. */
family          ::= NAME "family" ( "{" node-type* "}" | ";" ) ;
/* A question mark after the type makes it optional. An attribute's NAME joins
   its words with `-` only, here and wherever it's named: `--` is kept as the
   separator of a nested node type's name. */
attribute       ::= NAME ":" WS ( attribute-type [ "?" | collection ]
                    | defaults [ collection ] ) ";" ;
/* `*` makes a list, `#` a hash. */
collection      ::= "*" | "#" ;
/* `a | b` is a union. A literal alone is a default, typing the attribute. */
attribute-type  ::= ( primitive | "json" | literal | enum | extension | cross-link )
                    ( "|" ( primitive | "json" | literal | enum | extension | cross-link ) )* ;
/* Names, as CSS writes keywords; a rule gives one bare: `severity: high;`. */
enum            ::= "enum" "(" NAME ( "," NAME )* ")" ;
/* Only configured, never built. */
primitive       ::= "string" | "number" | "integer" | "boolean" ;
literal         ::= STRING | NUMBER | "true" | "false" ;
/* A collection's default, as a rule writes it: several literals a list's,
   entries a hash's, the first literal typing the items. */
defaults        ::= literal ( "," literal )+ | STRING literal ( "," STRING literal )* ;
/* Built: a mark, a node type's NAME for a child node, or `node` for a child
   node of any type; `any` takes any value, a literal, JSON or a node of any
   type. */
extension       ::= mark | NAME | "node" | "any" ;
/* A mark holds a primitive; `mark` alone is `mark(true)`, and a literal,
   `mark(false)` or `mark("x")`, is its default, typing it; several are a
   collection's, so a `?` after them is a syntax error. */
mark            ::= "mark" [ "(" ( primitive | literal | defaults ) ")" ] ;
cross-link      ::= ref | rel ;
/* A reference names the far end's node type, a family, or `node`. */
ref             ::= "ref" "(" ( NAME | "node" ) ")" ;
/* A relation names the far end's node type, a family, or `node`, and its
   role; `opposite(attribute, role)`, right after it, names its way back, the
   multiplier coming last, never on a family's or `node`'s far end. */
rel             ::= "rel" "(" ( NAME | "node" ) role ")" [ opposite ] ;
opposite        ::= "opposite" "(" NAME role ")" ;
role            ::= [ "," NAME ] ;

/* Rules */

/* @source, @map and @target hold their tree's rules; an order after the
   at-rule covers every rule inside: `@source !derived { ... }`. `!optional`,
   before the order, lets the rules it covers miss, as an order covers them. */
rules           ::= ( "@source" | "@map" | "@target" ) [ OPTIONAL ] [ order ] "{" rule* "}" ;
rule            ::= selector-list [ OPTIONAL ] [ order ] block ;
/* A declaration ends with ';', the last one in a block too:
   `{ entity: auto; }`. Only a node, ending with '}', needs none:
   `ui-data: { ... }`. A ';' after a '}' or another ';' is an empty
   declaration, skipped. */
block           ::= "{" ( declaration | rule | error | ";" )* "}" ;

/* Fails the build on every node the rule matches, its text the message, once
   every rule of its pass has run. */
error           ::= "@error" STRING ";" ;

/* Parts are a tier, a level and an offset, in that order, each optional but
   one at least: `!derived override max-5`, `!+10`; a global order takes an
   anchor, `!global absolutemin`, `!global max-5`. Tier and level names are
   built in (main, base) or @layer's. `!default` is DEFAULT and `!optional`
   OPTIONAL, never an order. */
order           ::= "!" ( "global" ANCHORED | NAME [ NAME ] [ OFFSET ] | OFFSET ) ;

/* A custom attribute, `--page-name: attr(id);`, is for `var()` in the rules
   below; it's never exported. Rules take JSON for an attribute typed `json`,
   whose value is literal JSON: braces whose first token is a STRING, or
   brackets; and for a node, built from it. `{}` is a node. `!default` gives a
   value only if the attribute is still empty. */
declaration     ::= NAME ":" WS
                    ( ( values | entries | json ) [ DEFAULT ] [ order ] ";" | nodes )
                  | custom-attribute ;
/* A custom attribute holds a value, a list, entries or JSON, never a node. */
custom-attribute ::= CUSTOM-NAME ":" WS ( values | entries | json ) [ DEFAULT ] [ order ] ";" ;
/* Any JSON value, for a json attribute; a literal alone parses as a value,
   its type deciding it's JSON. */
json            ::= JSON-OBJECT | JSON-ARRAY | literal | "null" ;
/* A hash's entries, each a key, then its value: `"page-title" "Order"`. An
   entry adds its key, or renews it; the hash keeps the others. */
entries         ::= entry ( "," entry )* ;
entry           ::= key ( item | call ) ;
nodes           ::= node ( "," node )* ;
/* A node, built, then configured by its block: `{ ... }` in an attribute that
   names its type, `data-table { ... }` in one that allows any. A key, text or a
   call giving text, goes first and gives it its ID, as a `Map` entry's key, a
   call giving several texts an entry each: `"new" { ... }`, `"main" badge;`. A
   key alone, `"new"`, or a type alone, `tag`, parses as a value, which a child
   node's attribute reads as an empty node. `!default` and the order go before
   '{'; `!default` builds it only if the attribute is still empty. A JSON
   object, or a call giving one, builds a node as the tree reads JSON. */
node            ::= [ key ] [ NAME ] [ DEFAULT ] [ order ] block | key [ NAME ] | NAME ;
key             ::= STRING | call ;

/* Selectors */

/* As in CSS, a selector list holds complex selectors, a complex selector is
   compound selectors joined by combinators, and a compound selector is a type
   selector and its subtype selectors. */
selector-list   ::= complex-selector ( "," complex-selector )* ;
/* A selector inside `select()`, `:has()` or a nested rule is relative: none
   or a space walks descendants, `>` steps to a child, and a first compound
   selector of only `::x` is the starting node's own attribute. */
complex-selector ::= [ ">" ] compound-selector ( combinator compound-selector )* ;
/* `>` steps into a child, `->` crosses a ref, a relation or the parent, `~`
   reaches later siblings, a space walks descendants. `->` follows a compound
   selector ending in `::x`, the attribute it crosses. */
combinator      ::= WS | [ WS ] ( ">" | "->" | "~" ) [ WS ] ;

/* A compound selector is never empty. Its type selector, a NAME, names a node
   type, or a family, as `:is()` of its members; `cttl` names the root node's;
   left out, it is `*`, the universal selector. `&` stands in one
   compound selector of a complex selector at most. */
compound-selector ::= ( ( NAME | "*" | "cttl" ) [ "&" ] | "&" ) subtype-selector* [ pseudo-node ]
                    | subtype-selector+ [ pseudo-node ]
                    | pseudo-node ;

/* The extension selector `.x` is `[x]`, a mark, a child node, a ref, the
   parent or a role; `..x` is `:rel(x)`. `.x(subtype-selectors)` is
   `[x subtype-selectors]`: a child
   node, one item of a list, or the node a ref points at, passing every one of
   its subtype selectors. Every short selector has a long form, a
   pseudo-extension: `[x ...]` and `.x` are `:attr(x ...)`, `..x` is
   `:rel(x)`. */
subtype-selector ::= "#" NAME | "#(" value ")" | "." NAME [ "(" subtype-selectors ")" ]
                    | ".." NAME | "[" attribute-selector "]" | pseudo-extension ;
subtype-selectors ::= subtype-selector+ ;

/* An attribute compared to a value, or an attribute holding a node, selected
   as one, brackets included: `[property-type[is-enum]]`. Its subtype
   selectors test that node, in any order, as a compound selector's do:
   `[a.b]` is `[a[b]]`, and `[a.b#x]` is `[a#x.b]`. */
attribute-selector ::= NAME [ attr-matcher operand | subtype-selectors ] ;
attr-matcher    ::= "=" | "^=" | "$=" | "*=" | "~=" | "<" | "<=" | ">" | ">=" ;
/* Text is always a STRING; a call computes the operand from the node being
   tested, as `#( value )` does an ID; `none` and `empty` match what an
   attribute lacks. */
operand         ::= STRING | NUMBER | "true" | "false" | "none" | "empty" | call ;

/* Which argument a pseudo-extension takes depends on its name:
     :has, :is, :not, :target-is,
     :target-not                        selector-list
     :some, :every                      a value, the list, then `,` and
                                        subtype-selectors, tested on the
                                        node per item
     :attr                              attribute-selector, spaces allowed
     :rel                               NAME, read as a selector-list
     :source-type                       NAME
     :nth-child, :nth-last-child        NUMBER, then `of` and a selector-list,
                                        optional
     :first-child, :last-child,
     :only-child, :root, :scope,
     a node type's name                 none
   A node type's name is short for `:source-type(NAME)`, on a target node
   only; a pseudo-extension of the language's own wins it, so `:source-type(root)`
   reaches a node type named `root`. A complex selector inside `:is()`,
   `:not()`, `:target-is()` or `:target-not()` ends at the node, its ancestors
   leading down to it, never at a pseudo-node, as in CSS; the last two match
   the target's own ancestors. */
pseudo-extension ::= ":" NAME [ "(" pseudo-argument ")" ] ;
pseudo-argument ::= selector-list | attribute-selector | value "," subtype-selectors
                    | NUMBER [ "of" selector-list ] ;

/* An attribute itself, alone only for `content`, an export's `file` or a
   list's positions; the parentheses keep the positions whose node matches. */
pseudo-node     ::= "::" NAME [ "(" subtype-selectors ")" ] ;

/* Values */

/* `auto`, `none`, `empty` and a call stand alone; a list's items are
   strings, numbers and other names, `true` and `false` among them. `auto`
   goes only to a declaration: in a call it means nothing, a syntax error. */
values          ::= value | "auto" | item ( "," item )+ ;
value           ::= item | "none" | "empty" | call ;
/* A NAME but `auto`, `none` and `empty`, which stand alone. */
item            ::= STRING | NUMBER | NAME ;

/* Calls are prefix: `title(attr(id))`. Two texts side by side are a hash entry,
   never joined: `concat()` or `join()` joins them. Most calls take values;
   those taking anything else have their own rule: `select()` takes selectors,
   `append()` items and `var()`, `remove()` items, `select()` and `var()`,
   `move()` an item by text or ID, then where it goes, and `attr()` an
   attribute's name, `of` a node, then a fallback, `none` the same as none. Any
   other NAME parses as a call, and is a build error with a "did you mean"
   hint, not a syntax error.
   A function's rule shows the arguments it takes; too many or too few still
   parse, and fail as `call-failed`. */
call            ::= append | attr | content | current | item-of | key | move | remove | scope
                  | select | sort | value-of | var
                  | article | camel | constant | kebab | lower | pascal | plural
                  | replace | replace-all | sentence | singular | snake | split | title
                  | upper | without-words | words
                  | concat | distinct | first | insert | join | keys | last | nth
                  | to-sorted | without
                  | NAME "(" [ value ( "," value )* ] ")" ;
append          ::= "append" "(" ( item | var ) ( "," ( item | var ) )* ")" ;
attr            ::= "attr" "(" NAME [ "of" value ] [ "," value ] ")" ;
/* `content()` reads what a rule reads from: a target's source, a source's own
   place, or an import's file. */
content         ::= "content" "(" ")" ;
/* `current()` gives the rule's node; given a value, it reads it there. */
current         ::= "current" "(" [ value ] ")" ;
/* `item()` reads the item a `sort()` or `to-sorted()` key is on, or the one
   `:some()` and `:every()` test the node for. */
item-of         ::= "item" "(" ")" ;
/* `key()` reads a hash entry's key or a node's ID. */
key             ::= "key" "(" value ")" ;
/* `move()`'s places are a position's, an item named the same way. */
move            ::= "move" "(" id "," ( "first" | "last"
                    | ( "after" | "before" ) "(" id ")" | INDEX ) ")" ;
/* An item by its value, key or ID, exactly, or a node by `#` as a selector
   finds it: `#get-drafts`. */
id              ::= STRING | "#" NAME ;
remove          ::= "remove" "(" ( item | select | var ) ( "," ( item | select | var ) )* ")" ;
/* `scope()` gives the node at `:scope`; given a value, it reads it there. */
scope           ::= "scope" "(" [ value ] ")" ;
select          ::= "select" "(" selector-list ")" ;
/* `sort(key)`: the key read per item, `item()` giving it. */
sort            ::= "sort" "(" value ")" ;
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
title           ::= "title" "(" value ")" ;
upper           ::= "upper" "(" value ")" ;
without-words   ::= "without-words" "(" value ( "," value )+ ")" ;
words           ::= "words" "(" value ")" ;

/* List functions */

concat          ::= "concat" "(" value ( "," value )* ")" ;
distinct        ::= "distinct" "(" value ")" ;
first           ::= "first" "(" value [ "," value ] ")" ;
insert          ::= "insert" "(" value "," position "," value ")" ;
join            ::= "join" "(" value [ "," value ] ")" ;
keys            ::= "keys" "(" value ")" ;
last            ::= "last" "(" value [ "," value ] ")" ;
nth             ::= "nth" "(" value "," value ")" ;
/* `to-sorted(list, key)`: the key read per item, `item()` giving it. */
to-sorted       ::= "to-sorted" "(" value "," value ")" ;
without         ::= "without" "(" value ( "," value )+ ")" ;
/* Tokens */

/* Every word starts with a letter: `order-v2`, `data-table--column`.
   A backslash makes the next character part of a name, as in CSS:
   `order\.line`. Backticks write a name exactly as the tree does, never a
   keyword: `` `OrderLine` ``, `` `List<T>` ``, a backtick in it doubled. */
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

/* An at-keyword is one token, as in CSS: `@source`, never `@` and a name. */
AT-KEYWORD      ::= "@" NAME ;

/* Strict JSON, per RFC 8259, read by a JSON parser. */
JSON-OBJECT     ::= "{" [ STRING ":" JSON-VALUE ( "," STRING ":" JSON-VALUE )* ] "}" ;
JSON-ARRAY      ::= "[" [ JSON-VALUE ( "," JSON-VALUE )* ] "]" ;
JSON-VALUE      ::= JSON-OBJECT | JSON-ARRAY | STRING | NUMBER | "true" | "false" | "null" ;

/* An anchor with its shift is one token: `max-5` is max minus 5, never a
   name, since the words are reserved. An offset past its level's bounds
   (`absolutemin-5`, `min-11`, `max+11`, `absolutemax+5`) is an error. */
OFFSET          ::= ANCHORED | SHIFT ;
ANCHORED        ::= ( "min" | "max" | "absolutemin" | "absolutemax" ) [ SHIFT ] ;
SHIFT           ::= ( "+" | "-" ) "0-9"+ ;
/* What an unknown at-rule holds before its ';' or block. */
PRELUDE         ::= "any but ; or {"* ;
```
