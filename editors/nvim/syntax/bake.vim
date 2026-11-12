" CTT Sheets (.bake). Regex only, from docs/bake.ebnf.md: it colours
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
exe 'syn match bakeElement /' . s:name . '\ze\%(::\|:[a-z]\|[.#[&]\|\s*[{!,>~)]\|\s*->\|\s\+\%([a-z*.#[]\|::\)\)/'

" Selector parts.
exe 'syn match bakePseudo /:\@<!:' . s:name . '/'
syn match bakeScope /:\@<!:\%(root\|scope\)\>/
exe 'syn match bakeSlot /::' . s:name . '/'
exe 'syn match bakeRelation /\.\.' . s:name . '/'
exe 'syn match bakeAnnotation /\.' . s:name . '/'
exe 'syn match bakeId /#' . s:name . '/'
syn match bakeId /#(/me=e-1
exe 'syn match bakeField /\[\zs' . s:name . '/'
syn match bakeOperator /[\^$*~<>]\?=/
exe 'syn match bakeAttrValue /\%([\^$*~]\?=\)\@<=' . s:name . '/'
syn match bakeOperator /->\|[<>,&*~|?]/

" Declarations and settings: a name, a ':' and whitespace.
exe 'syn match bakeProperty /' . s:name . '\%(\.' . s:name . '\)*\ze:\%(\s\|$\)/'

" Expressions.
exe 'syn match bakeFunction /' . s:name . '\ze(/'
exe 'syn match bakeVariable /--' . s:name . '/'
syn keyword bakeBoolean true false none auto empty
syn keyword bakeType mark any string number integer boolean array object
syn match bakeNumber /\%([a-z0-9-]\)\@1<!-\?\d\+\%(\.\d\+\)\?\>/

" Values: after a ':' and a space, up to ';', '{' or '}'. Selectors inside
" select() keep their colours.
syn region bakeValue start=/:\s/ end=/\ze[;{}]/ contains=bakeWord,bakeScope,bakeFunction,bakeVariable,bakeString,bakeNumber,bakeBoolean,bakeType,bakeOperator,bakeOrder,bakeDefault,bakeComment,bakePseudo,bakeSlot,bakeRelation,bakeAnnotation,bakeId,bakeField

" At-rules, and the word naming their tree or part: `@import source`,
" `@source schema`, `@export source tree`, and `source`, `target` as inner
" blocks.
syn match bakeStatement /^\s*\zs@\%(require\|config\|layer\|import\|source\|map\|target\|export\)\>/
syn match bakeDefineKind /\%(@\%(import\|export\)\s\+\)\@<=\%(source\|target\)\>/
syn match bakeDefineKind /\%(@\%(source\|target\)\s\+\)\@<=\%(schema\|tree\)\>/
syn match bakeDefineKind /^\s*\zs\%(source\|target\)\ze\%(\s*[{"]\|\s\+\%(schema\|tree\)\>\)/
syn match bakeDefineKind /\%(@\%(import\|export\)\s\+\%(source\|target\)\s\+\)\@<=\%(schema\|tree\)\>/
" Inside a block: `source tree {`, `tree { ... }` holding export rules, and
" `schema { ... }` holding a schema export's options.
syn match bakeDefineKind /\%(^\s*\%(source\|target\)\s\+\)\@<=\%(schema\|tree\)\>/
syn match bakeDefineKind /^\s*\zs\%(tree\|schema\)\ze\s*{/

" Orders: `!` up to `{`, `}`, `;`, the next `!`, a `//` or the line's end.
syn match bakeOrder /!\%(default\>\)\@!\%([^{};!/]\|\/\/\@!\)*/
syn match bakeDefault /!default\>/

syn region bakeString start=/"/ skip=/\\./ end=/"/ contains=bakeEscape oneline
syn match bakeEscape /\\./ contained

syn keyword bakeTodo TODO FIXME XXX NOTE contained
syn region bakeComment start=+/\*+ end=+\*/+ contains=bakeTodo
syn match bakeComment +//.*$+ contains=bakeTodo

hi def link bakeComment    Comment
hi def link bakeTodo       Todo
hi def link bakeString     String
hi def link bakeEscape     SpecialChar
hi def link bakeNumber     Number
hi def link bakeBoolean    Boolean
hi def link bakeStatement  Statement
hi def link bakeDefineKind Statement
hi def link bakeType       Special
hi def link bakeWord       Type
hi def link bakeOrder      PreProc
hi def link bakeDefault    Special
hi def link bakeElement    Type
hi def link bakePseudo     Character
hi def link bakeScope      Statement
hi def link bakeSlot       Identifier
hi def link bakeAnnotation Character
hi def link bakeRelation   Character
hi def link bakeId         Character
hi def link bakeField      Identifier
hi def link bakeAttrValue  String
hi def link bakeProperty   Identifier
hi def link bakeOperator   Operator
hi def link bakeFunction   Function
hi def link bakeVariable   Special

let b:current_syntax = "bake"
