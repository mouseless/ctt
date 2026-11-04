" Baked Rule Sheets (.bake). Regex only, from docs/bake.ebnf: it colours
" tokens and doesn't parse, so an element and a value can look alike.

if exists("b:current_syntax")
  finish
endif

syn iskeyword @,48-57,-,_

" A name: a letter first, then letters, digits and dashes; `\` escapes.
let s:name = '\%([a-z]\|\\.\)\%([a-z0-9-]\|\\.\)*'

" Later definitions win when two matches start at the same place.

" Elements: a name a filter or part follows directly, or a block, a list or
" a combinator; in enrich targets a kind (`type method#delete`).
exe 'syn match bakeElement /' . s:name . '\ze\%(::\|:[a-z]\|[.#[&]\|\s*[{!,>]\)/'

" Selector parts.
exe 'syn match bakePseudo /:\@<!:' . s:name . '/'
exe 'syn match bakeSlot /::' . s:name . '/'
exe 'syn match bakeRelation /\.\.' . s:name . '/'
exe 'syn match bakeAnnotation /\.' . s:name . '/'
exe 'syn match bakeId /#' . s:name . '/'
syn match bakeId /#(/me=e-1
exe 'syn match bakeField /\[\zs' . s:name . '/'
syn match bakeOperator /[\^$*]\?=/
exe 'syn match bakeAttrValue /\%([\^$*]\?=\)\@<=' . s:name . '/'
syn match bakeOperator /[>,&*]/

" Declarations and settings: a name, a ':' and whitespace.
exe 'syn match bakeProperty /' . s:name . '\%(\.' . s:name . '\)*\ze:\%(\s\|$\)/'

" Expressions.
exe 'syn match bakeFunction /' . s:name . '\ze(/'
exe 'syn match bakeVariable /--' . s:name . '/'
syn match bakeFunction /\<\%(l\|l10n\|localize\)\ze`/
syn keyword bakeBoolean true false none
syn match bakeNumber /\%([a-z0-9-]\)\@1<!-\?\d\+\%(\.\d\+\)\?\>/

" Values: after a ':' and a space, up to ';', '{' or '}'. There a '.name' is
" a field and '.name(' a call, never an annotation filter.
exe 'syn match bakeChain /\.' . s:name . '/ contained'
exe 'syn match bakeMethod /\.' . s:name . '\ze(/ contained'
syn region bakeValue start=/:\s/ end=/\ze[;{}]/ contains=bakeChain,bakeMethod,bakeElement,bakeFunction,bakeVariable,bakeString,bakeNumber,bakeBoolean,bakeOperator,bakeOrder,bakeDefault,bakeComment,bakePseudo,bakeId

" Statements.
syn match bakeStatement /^\s*\zs\%(import\|config\|export\|define\)\>/
syn match bakeDefineKind /\%(\<define\s\+\)\@<=\%(annotation\|relation\|node\|layer\|model\|metamodel\)\>/
syn match bakeTarget /^\s*\zs\%(annotations\|relations\|slots\|nodes\)\ze\s*[!{]/

" Orders: `!` up to `{`, `}`, `;`, the next `!`, a `//` or the line's end.
syn match bakeOrder /!\%(default\>\)\@!\%([^{};!/]\|\/\/\@!\)*/
syn match bakeDefault /!default\>/

syn region bakeString start=/"/ skip=/\\./ end=/"/ contains=bakeEscape oneline
syn region bakeString start=/`/ skip=/\\./ end=/`/ contains=bakeEscape oneline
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
hi def link bakeDefineKind Type
hi def link bakeTarget     Statement
hi def link bakeOrder      PreProc
hi def link bakeDefault    Special
hi def link bakeElement    Tag
hi def link bakePseudo     Keyword
hi def link bakeSlot       Label
hi def link bakeAnnotation Type
hi def link bakeRelation   Type
hi def link bakeId         Constant
hi def link bakeField      Identifier
hi def link bakeAttrValue  String
hi def link bakeProperty   Identifier
hi def link bakeOperator   Operator
hi def link bakeFunction   Function
hi def link bakeVariable   Special
hi def link bakeChain      Identifier
hi def link bakeMethod     Function

let b:current_syntax = "bake"
