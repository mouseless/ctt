# Crystal

Reusable as-is across Crystal repos; general rules live in
[.agents/generic.md](generic.md).

## Code style

`crystal tool format` is the layout authority, never hand-formatted against;
`crystal tool format --check` is parking's check. Match the surrounding code,
not another language's conventions.

- A type with behaviour, methods or a `record` with a `do ... end` block, gets
  its own file, named after it. One-line `record`s and plain enums live in
  their area's file; a strategy nested under the abstract type it extends stays
  in its file (`Trees::TreeName::Source`). `require` loads files, not types.
- A folder is a namespace (`module App::Parsing`, compact form). A type from
  another folder is named from the shared parent (`Syntax::Rule`). Files group
  by concern; a folder's name isn't repeated in its main type's file
  (`domain/model.cr`).
- A static-only module ends in `Helper`, singular; a mixin doesn't. A type is
  named after one instance (`Matrix`, `CustomAttributes`); a folder may be
  plural (`Selectors`).
- One error class per error, holding its message, never one built at the
  `raise`; a folder's errors share its `errors.cr`, alphabetical, a base class
  first.
- Members: `include`, constants (grouped by prefix), nested types, class
  members, then fields, properties, constructor, methods, a blank line between
  fields and properties. A `self.` method goes above every instance member, its
  getters too. Constants of a group share a prefix (`MODE_DEV`), a blank line
  between groups.
- A closed set the code branches on is an enum matched with `case ... in`, its
  text at the edges; a set read once through a table stays string constants.
- Blank line before a method's last expression after several statements, and
  before a bare `return` or `raise`; after a guard, unless a guard of its kind
  or an `end` follows, never before one; after a multi-line `end`; after the
  `include` lines.
- Lines within 120 columns; a long signature or call goes one argument per line,
  each with a trailing comma, the `)` on its own line. A signature with a
  default breaks after its `(`, each optional parameter on a line of its own. A
  chain breaks before the `.`.
- A class with no body is one line, `class ConfigError < Error; end`.
- **No comments in code**, in `src`, `spec` and `bench`, not even trailing:
  write clean code instead, a fact going into a name. Only `# TEMP` and
  `# NOTE` stay.

## Gotchas

- `OptionParser#parse` consumes its array: record what's needed in the handlers.
- A variable reused across `if` branches keeps every type it had: give each
  branch its own names.
- `x.try { ... } || fallback` runs the fallback when the block gives `nil`; use
  `if`/`else`.
- `File.write` makes `0o644` files unless `perm:` says otherwise.
- `io.puts(object)` adds a newline even when its text ends in one.
- A private class method can't be called from an instance method; make it a
  private instance method, or `protected def self.x`.
- An alias of a union of one parent's subtypes collapses to the parent: write
  the union inline, `is_a?(A | B)`.
- Keywords (`select`, `in`, `out`, `lib`, `annotation`) can't name a local or a
  parameter, though a method on a receiver may (`Array#select`).
