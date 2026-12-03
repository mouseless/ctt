# Crystal

Reusable as-is across Crystal repos; general rules live in
[.agents/generic.md](generic.md).

## Code style

`crystal tool format` is the layout authority; never hand-format against it.
`crystal tool format --check` is the formatter's check for parking. Other rules
are added here as the user decides them; until then, match the surrounding code,
not another language's conventions.

- A type with behaviour (methods, or a `record` with a `do ... end` block) gets
  its own file, named after it. One-line `record`s and plain enums live in their
  area's file, such as a token record next to its kind enum in `token.cr`.
  Strategies nested under the abstract type they extend, the strategy pattern
  standing in for Java's enum with a body per member, stay in its file
  (`Trees::TreeName::Source` in `tree_name.cr`). `require` loads files, not
  types.
- A module holding only static methods (`def self.`) ends in `Helper`,
  singular, so it's spotted at a glance; a mixin, included by a class, doesn't.
- A class, struct or record is named after what one instance represents:
  `Matrix` for one holding the layers' matrix, `CustomAttributes` for one
  holding every custom attribute. A namespace, a folder, may be plural
  (`Selectors`).
- Errors are classes, one per distinct error, holding their own message
  (`raise UnknownExportError.new(position, name)`, never a message built at the
  raise). A folder's errors share its `errors.cr`, in alphabetical order, the
  one exception to a file per type. A base class it defines comes first, and it
  requires those it extends from elsewhere, as files load alphabetically.
- A folder is a namespace, as in Crystal's standard library:
  `src/app/parsing/rule_parser.cr` holds `App::Parsing::RuleParser`, opened in
  compact form (`module App::Parsing`) so files gain no indentation. A type from
  another folder is named from the shared parent (`Syntax::Rule`). Group files
  by concern, and don't repeat a folder's name in its main type's file
  (`domain/model.cr`, not `model/model.cr`).
- Blank lines, the minimum that keeps code readable (the formatter keeps them
  but never adds any):
  - before a method's last expression when more than one statement comes
    before it, and always before a bare `return` or `raise`, one with no `if`
    or `unless`, unless it opens its block;
  - after a guard (`return ... if`, `raise`, `next`, `break`, a `fail`) unless a
    one-line guard of the same kind or an `end` follows, so a `return` and a
    `raise`, or a guard and an `if` block, read as two steps; never before a
    guard, as it checks what the lines above set up, not even after a
    multi-line `end`;
  - after a multi-line `end` or `}` unless another closer or a guard follows;
  - after a type's `include` lines, as a group.
- A type's members go in this order: its `include` lines, constants, nested
  types (`record`, `alias`, `enum`, a class), then its class-level members
  (`@@x`, `class_getter`, `def self.`, a macro), then its instance ones. Within
  each level: fields, properties (`getter`, `setter`, `property`, each a field
  and its reader in one), computed properties (`delegate`), the constructor,
  then methods, a `def` computing a value included. An `include` of a module
  the same file defines stays after it (`error.cr`).
- Constants that belong together share a prefix naming their group (`MODE_DEV`,
  `MODE_PROD`; `EXIT_SUCCESS`), and a blank line sets each group apart. They go
  at the top of their type, before any `record` or method.
- A closed set the code branches on, per node or per candidate, is an enum,
  matched with `case ... in` so the compiler checks every member
  (`Selectors::AttributeMatcher`); its text stays at the edges, parsing and
  messages. A set read once and dispatched by a table, the commands, settings
  and at-rules, stays string constants.
- Keywords can't name a local variable or a parameter: `annotation`, `lib`,
  `in`, `out` and `select` among them (checked with the compiler), though a
  method called on a receiver may use one (`Array#select`). Pick another word
  (`entry`, `dir`, `marker`).
- Lines stay within 120 columns. A signature or call that would go over puts one
  argument per line, each ending with a comma but a block parameter, the closing
  `)` on its own line at the opening line's indent, its return type or block
  after it (`) : Nil`, `) do |x|`); a macro call without parentheses, a `record`
  included, is one line or one argument per line, each after the macro's name
  and comma, indented once. A chain breaks before the `.`, and a long string
  splits with `"..." \`. The formatter keeps all of these but never wraps on its
  own. A signature with a default breaks after its `(` whatever its length: its
  required parameters together on the next line, each optional one on a line of
  its own, a block parameter last, then the `)` (`Project#run`); a `*` stays
  where it stands, on its own line (`Paint#style`), and required parameters too
  long for one line go one per line (`Declaration#initialize`).
- **Hard rule: no comments in code**, in `src`, `spec` and `bench` alike, not
  even a trailing one, but `# TEMP` and `# NOTE` markers. A fact the code
  doesn't show goes into a name: a method, a parameter, a constant.
- A class or struct with no body goes on one line,
  `class ConfigError < Error; end`. Methods have no one-line form: the formatter
  expands `def x; ...; end`, and Crystal has no `def x = ...`.

## Gotchas

Each checked with the compiler.

- `OptionParser#parse` consumes the array it's given: record what you need in
  the handlers, not by reading the arguments afterwards.
- A variable reused across `if`/`elsif` branches keeps every type it had, so
  `want` holding a `Hash` in one branch and an `Array` in the next is a union in
  both; give each branch its own names.
- `x.try { ... } || fallback` also runs the fallback when the block returns
  `nil`, as a `JSON::Builder` write does; use `if`/`else`.
- `File.write` creates `0o644` files unless `perm:` says otherwise; pass it
  where the user must be able to overwrite them.
- `io.puts(object)` writes `object` then a newline, even when its text already
  ends in one, as a `String`'s doesn't; pass `object.to_s` where it does.
- A private class method (`private def self.x`) can't be called from an
  instance method, not even as `self.class.x`; make it a private instance
  method, or `protected def self.x` called as `self.class.x`.
- An alias of a union of one abstract parent's subtypes collapses to the parent:
  `is_a?(Named)` with `alias Named = A | B` passes a `C` too, and narrows
  nothing. Write the union inline, `is_a?(A | B)`.
