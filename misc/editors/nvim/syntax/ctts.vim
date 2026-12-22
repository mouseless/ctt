" CTT Sheets (.ctts). Regex only, from lang/cttl.ebnf.md: it colours
" tokens and doesn't parse, so a type selector and a value can look alike.

if exists("b:current_syntax")
  finish
endif

syn iskeyword @,48-57,-,_

" A name: a letter first, then letters, digits and dashes; `\` escapes.
let s:name = '\%([a-z]\|\\.\)\%([a-z0-9-]\|\\.\)*'

" Later definitions win when two matches start at the same place.

" A bare word in a value (`queried-by`, `derived base`, `en`): first, so every
" other match wins over it.
exe 'syn match cttsWord /' . s:name . '/ contained'

" Type selectors: a name a subtype selector or pseudo-node follows directly, or
" a block, a list or a combinator, on its line or the next: a node type
" (`type method#delete`, `label:*piece`).
exe 'syn match cttsTypeSelector /' . s:name . '\ze\%(::\|:[a-z*]\|[.#[&]\|\_s*[{!,>~)]\|\_s*->\|\s\+\%([a-z*.#[]\|::\)\)/'
" A bare name in a schema, `paginator;` or a family's member, alone on its line
" or after a `{` or `;`, `{ inner; label; }`: a node type.
exe 'syn match cttsTypeSelector /\%(\%(^\|[{;]\)\s*\)\@<=' . s:name . '\ze\s*;/'
" `family` after a family's name: `component family { ... }`, `panel family;`.
syn match cttsKeyword /\%(\S\s\+\)\@<=family\ze\s*[{;]/

" Selector parts, by CSS's names: pseudo-extensions (`:first-child`),
" pseudo-nodes (`::actions`), relations (`..label`), extension selectors
" (`.entity`), ID selectors (`#order`, `` #`List<T>` ``), attributes in an
" attribute selector, and its matchers.
exe 'syn match cttsPseudoExtension /:\@<!:' . s:name . '/'
" `:*`, a source's family, alone or before its name: `:*piece`.
syn match cttsPseudoExtension /:\@<!:\*/
syn match cttsScope /:\@<!:\%(root\|scope\)\>/
exe 'syn match cttsPseudoNode /::' . s:name . '/'
exe 'syn match cttsRelation /\.\.' . s:name . '/'
exe 'syn match cttsExtensionSelector /\.' . s:name . '/'
exe 'syn match cttsIdSelector /#' . s:name . '/'
syn match cttsIdSelector /#`[^`]*`/
syn match cttsIdSelector /#(/me=e-1
syn match cttsExactName /`[^`]*`/
exe 'syn match cttsAttribute /\[\zs' . s:name . '/'
" Combinators (`->`, `>`, `~`) and the rest, `,`, `&`, `*`, `+`, `|`, `?`,
" before the matchers, so `*=` and `<=` stay one matcher. A `+` before a digit
" is a shift's sign, not a plus list's.
syn match cttsDelimiter /[,&*|?]/
syn match cttsDelimiter /+\d\@!/
syn match cttsCombinator /->\|[<>~]/
syn match cttsMatcher /[\^$*~<>]\?=/
exe 'syn match cttsAttrValue /\%([\^$*~]\?=\)\@<=' . s:name . '/'

" Declarations and settings: a name, a ':' and whitespace.
exe 'syn match cttsProperty /' . s:name . '\ze:\%(\s\|$\)/'

" Expressions.
exe 'syn match cttsFunction /' . s:name . '\ze(/'
exe 'syn match cttsVariable /--' . s:name . '/'
syn keyword cttsBoolean true false none auto empty
syn keyword cttsType mark node any integer cttl
" A type a function shares its name with: a call of it is a function's,
" `string(attr(rank))`, and so is an enum's list, `enum(low, high)`.
syn match cttsType /\<\%(json\|string\|number\|boolean\|enum\)\>(\@!/
syn keyword cttsKeyword of
syn match cttsNumber /\%([a-z0-9-]\)\@1<!-\?\d\+\%(\.\d\+\)\?\>/

" `json(...)` holds JSON up to its own `)`: its strings, numbers, `null`, `true`
" and `false`, and the calls it wraps, `json(attr(data))`.
let s:json = 'cttsJsonParen,cttsJsonLiteral,cttsJsonDelimiter,cttsString,cttsNumber,cttsFunction,cttsVariable,cttsKeyword,cttsWord,cttsComment'
exe 'syn region cttsJson matchgroup=cttsFunction start=/\<json(/ end=/)/ contains=' . s:json
exe 'syn region cttsJsonParen start=/(/ end=/)/ contained transparent contains=' . s:json
syn keyword cttsJsonLiteral null true false contained
syn match cttsJsonDelimiter /[{}[\]:,]/ contained

" Values: after a ':' and a space, up to ';', '{' or '}'. Selectors inside
" select() keep their colours.
let s:value = 'cttsWord,cttsScope,cttsJson,cttsFunction,cttsVariable,cttsString,cttsNumber,cttsBoolean,cttsType,cttsKeyword,cttsDelimiter,cttsCombinator,cttsMatcher,cttsOrder,cttsDefault,cttsComment,cttsPseudoExtension,cttsPseudoNode,cttsRelation,cttsExtensionSelector,cttsIdSelector,cttsExactName,cttsAttribute'
exe 'syn region cttsValue start=/:\s/ end=/\ze[;{}]/ contains=' . s:value
" A list's items after a node's block: `child { ... }, "main" child;`.
exe 'syn region cttsValue start=/}\@<=\s*,/ end=/\ze[;{}]/ contains=' . s:value

" At-rules, and the word naming their tree or part: `@import source`,
" `@source schema`, `@export source tree`, and `source`, `target` as inner
" blocks.
syn match cttsStatement /^\s*\zs@\%(require\|config\|layer\|import\|source\|map\|target\|export\)\>/
" `error "message"`, alone in a rule's block, in the error colour.
syn match cttsDeclaredError /\<error\s\+"\%([^"\\]\|\\.\)*"/
syn match cttsTreePart /\%(@\%(import\|export\)\s\+\)\@<=\%(source\|target\)\>/
syn match cttsTreePart /\%(@\%(source\|target\)\s\+\)\@<=\%(schema\|tree\)\>/
syn match cttsTreePart /^\s*\zs\%(source\|target\)\ze\%(\s*[{"]\|\s\+\%(schema\|tree\)\>\)/
syn match cttsTreePart /\%(@\%(import\|export\)\s\+\%(source\|target\)\s\+\)\@<=\%(schema\|tree\)\>/
" Inside a block: `source tree {`, `tree { ... }` holding export rules, and
" `schema { ... }` holding a schema export's options.
syn match cttsTreePart /\%(^\s*\%(source\|target\)\s\+\)\@<=\%(schema\|tree\)\>/
syn match cttsTreePart /^\s*\zs\%(tree\|schema\)\ze\s*{/

" Orders: `!` up to `{`, `}`, `;`, the next `!`, a `//` or the line's end.
syn match cttsOrder /!\%(\%(default\|optional\)\>\)\@!\%([^{};!/]\|\/\/\@!\)*/
syn match cttsDefault /!\%(default\|optional\)\>/

syn region cttsString start=/"/ skip=/\\./ end=/"/ contains=cttsEscape oneline
syn match cttsEscape /\\./ contained

syn keyword cttsTodo TODO FIXME XXX NOTE contained
syn region cttsComment start=+/\*+ end=+\*/+ contains=cttsTodo
syn match cttsComment +//.*$+ contains=cttsTodo

hi def link cttsComment           Comment
hi def link cttsTodo              Todo
hi def link cttsString            String
hi def link cttsEscape            SpecialChar
hi def link cttsNumber            Number
hi def link cttsBoolean           Boolean
hi def link cttsStatement         Statement
hi def link cttsTreePart          Statement
hi def link cttsType              Special
hi def link cttsWord              Type
hi def link cttsOrder             PreProc
hi def link cttsDefault           Special
hi def link cttsKeyword           Keyword
hi def link cttsTypeSelector      Type
hi def link cttsPseudoExtension   Character
hi def link cttsScope             Statement
hi def link cttsPseudoNode        Identifier
hi def link cttsExtensionSelector Character
hi def link cttsRelation          Character
hi def link cttsIdSelector        Character
hi def link cttsExactName         Identifier
hi def link cttsAttribute         Identifier
hi def link cttsAttrValue         String
hi def link cttsProperty          Identifier
hi def link cttsMatcher           Operator
hi def link cttsCombinator        Operator
hi def link cttsDelimiter         Delimiter
hi def link cttsFunction          Function
hi def link cttsJsonLiteral       Boolean
hi def link cttsJsonDelimiter     Delimiter
hi def link cttsVariable          Special
hi def link cttsDeclaredError     DiagnosticError

let b:current_syntax = "ctts"
