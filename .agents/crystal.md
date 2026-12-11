# Crystal

Reusable as-is across Crystal repos; general rules live in
[.agents/generic.md](generic.md).

## Code style

`crystal tool format` is the layout authority; match the surrounding code.

- A type with behaviour gets its own file, named after it. A folder is a
  namespace (`module App::Parsing`, compact form).
- A static-only module ends in `Helper`. A type is named after one instance.
- One error class per error, holding its message; a folder's errors share its
  `errors.cr`, alphabetical.
- Members: `include`, constants (grouped by prefix), nested types, class
  members, then fields, properties, constructor, methods. A `self.` method goes
  above every instance member, its getters too.
- A closed set the code branches on is an enum matched with `case ... in`.
- Blank line before a method's last expression after several statements, after
  a guard, after a multi-line `end`.
- Lines within 120 columns; a long signature or call goes one argument per line.
- **No comments in code**: write clean code instead. Only `# TEMP` and `# NOTE`
  stay.

## Gotchas

- `OptionParser#parse` consumes its array.
- A variable reused across `if` branches keeps every type it had.
- `x.try { ... } || fallback` runs the fallback when the block gives `nil`.
- `File.write` makes `0o644` files unless `perm:` says otherwise.
- A private class method can't be called from an instance method.
- An alias of a union of one parent's subtypes collapses to the parent.
- Keywords (`select`, `in`, `out`, `lib`) can't name a local or a parameter.
