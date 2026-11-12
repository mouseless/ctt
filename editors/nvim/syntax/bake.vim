" Bake sheets (.bake). Regex only, from docs/bake.ebnf.md: it colours
" tokens and doesn't parse, so a type selector and a value can look alike.

if exists("b:current_syntax")
  finish
endif

syn iskeyword @,48-57,-,_

" A name: a letter first, then letters, digits and dashes; `\` escapes.
let s:name = '\%([a-z]\|\\.\)\%([a-z0-9-]\|\\.\)*'

" Later definitions win when two matches start at the same place.

" A bare word in a value (`queried-by`, `theme base`, `en`): first, so every
" other match wins over it.
exe 'syn match bakeWord /' . s:name . '/ contained'

" Type selectors: a name a subtype selector or pseudo-node follows directly, or
" a block, a list or a combinator: a node type (`type method#delete`).
exe 'syn match bakeTypeSelector /' . s:name . '\ze\%(::\|:[a-z]\|[.#[&]\|\s*[{!,>~)]\|\s*->\|\s\+\%([a-z*.#[]\|::\)\)/'

" Selector parts, by CSS's names: pseudo-extensions (`:first-child`),
" pseudo-nodes (`::actions`), relations (`..label`), extension selectors
" (`.entity`), ID selectors (`#order`, `` #`List<T>` ``), attributes in an
" attribute selector, and its matchers.
exe 'syn match bakePseudoExtension /:\@<!:' . s:name . '/'
syn match bakeScope /:\@<!:\%(root\|scope\)\>/
exe 'syn match bakePseudoNode /::' . s:name . '/'
exe 'syn match bakeRelation /\.\.' . s:name . '/'
exe 'syn match bakeExtensionSelector /\.' . s:name . '/'
exe 'syn match bakeIdSelector /#' . s:name . '/'
syn match bakeIdSelector /#`[^`]*`/
syn match bakeIdSelector /#(/me=e-1
syn match bakeExactName /`[^`]*`/
exe 'syn match bakeAttribute /\[\zs' . s:name . '/'
" Combinators (`->`, `>`, `~`) and the rest, `,`, `&`, `*`, `|`, `?`, before
" the matchers, so `*=` and `<=` stay one matcher.
syn match bakeDelimiter /[,&*|?]/
syn match bakeCombinator /->\|[<>~]/
syn match bakeMatcher /[\^$*~<>]\?=/
exe 'syn match bakeAttrValue /\%([\^$*~]\?=\)\@<=' . s:name . '/'

" Declarations and settings: a name, a ':' and whitespace.
exe 'syn match bakeProperty /' . s:name . '\ze:\%(\s\|$\)/'

" Expressions.
exe 'syn match bakeFunction /' . s:name . '\ze(/'
exe 'syn match bakeVariable /--' . s:name . '/'
syn keyword bakeBoolean true false none auto empty
syn keyword bakeType mark any string number integer boolean json
syn keyword bakeKeyword of
syn match bakeNumber /\%([a-z0-9-]\)\@1<!-\?\d\+\%(\.\d\+\)\?\>/

" Values: after a ':' and a space, up to ';', '{' or '}'. Selectors inside
" select() keep their colours.
syn region bakeValue start=/:\s/ end=/\ze[;{}]/ contains=bakeWord,bakeScope,bakeFunction,bakeVariable,bakeString,bakeNumber,bakeBoolean,bakeType,bakeKeyword,bakeDelimiter,bakeCombinator,bakeMatcher,bakeOrder,bakeDefault,bakeComment,bakePseudoExtension,bakePseudoNode,bakeRelation,bakeExtensionSelector,bakeIdSelector,bakeExactName,bakeAttribute

" At-rules, and the word naming their tree or part: `@import source`,
" `@source schema`, `@export source tree`, and `source`, `target` as inner
" blocks.
syn match bakeStatement /^\s*\zs@\%(require\|config\|layer\|import\|source\|map\|target\|export\)\>/
" `@error`, in a rule's block.
syn match bakeStatement /@error\>/
syn match bakeTreePart /\%(@\%(import\|export\)\s\+\)\@<=\%(source\|target\)\>/
syn match bakeTreePart /\%(@\%(source\|target\)\s\+\)\@<=\%(schema\|tree\)\>/
syn match bakeTreePart /^\s*\zs\%(source\|target\)\ze\%(\s*[{"]\|\s\+\%(schema\|tree\)\>\)/
syn match bakeTreePart /\%(@\%(import\|export\)\s\+\%(source\|target\)\s\+\)\@<=\%(schema\|tree\)\>/
" Inside a block: `source tree {`, `tree { ... }` holding export rules, and
" `schema { ... }` holding a schema export's options.
syn match bakeTreePart /\%(^\s*\%(source\|target\)\s\+\)\@<=\%(schema\|tree\)\>/
syn match bakeTreePart /^\s*\zs\%(tree\|schema\)\ze\s*{/

" Orders: `!` up to `{`, `}`, `;`, the next `!`, a `//` or the line's end.
syn match bakeOrder /!\%(default\>\)\@!\%([^{};!/]\|\/\/\@!\)*/
syn match bakeDefault /!default\>/

syn region bakeString start=/"/ skip=/\\./ end=/"/ contains=bakeEscape oneline
syn match bakeEscape /\\./ contained

syn keyword bakeTodo TODO FIXME XXX NOTE contained
syn region bakeComment start=+/\*+ end=+\*/+ contains=bakeTodo
syn match bakeComment +//.*$+ contains=bakeTodo

hi def link bakeComment           Comment
hi def link bakeTodo              Todo
hi def link bakeString            String
hi def link bakeEscape            SpecialChar
hi def link bakeNumber            Number
hi def link bakeBoolean           Boolean
hi def link bakeStatement         Statement
hi def link bakeTreePart          Statement
hi def link bakeType              Special
hi def link bakeWord              Type
hi def link bakeOrder             PreProc
hi def link bakeDefault           Special
hi def link bakeKeyword           Keyword
hi def link bakeTypeSelector      Type
hi def link bakePseudoExtension   Character
hi def link bakeScope             Statement
hi def link bakePseudoNode        Identifier
hi def link bakeExtensionSelector Character
hi def link bakeRelation          Character
hi def link bakeIdSelector        Character
hi def link bakeExactName         Identifier
hi def link bakeAttribute         Identifier
hi def link bakeAttrValue         String
hi def link bakeProperty          Identifier
hi def link bakeMatcher           Operator
hi def link bakeCombinator        Operator
hi def link bakeDelimiter         Delimiter
hi def link bakeFunction          Function
hi def link bakeVariable          Special

let b:current_syntax = "bake"
