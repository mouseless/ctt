# Functions

Not built yet. Rules call functions by name, `plural($type.name)`, or as a
filter, `:has-icon`. A name means a standard-library function (`l`, the text
conversions) or one of the run's plugin, decided before the run starts.

- Sheets never define functions or name a plugin; the command line does
  ([cli.md](../cli.md)). A run has at most one plugin, joined to bake as
  described in [plugins.md](../plugins.md).
- Function names come from the rules alone, so `bake check` resolves them
  without the model. A name that means nothing is a build error; so is a plugin
  function named like a built-in one, since nothing is overridden.
- Functions have no signatures: wrong arguments fail at the call, during the
  run, at the call's rule.
- A function used as a filter passes when its result is truthy, and gets the
  member first: `:has-icon` calls `has-icon($member)`, `:in-module("sales")`
  calls `in-module($member, "sales")`.
- Functions are deterministic: a result is cached by function and arguments for
  the run. One the plugin marks `no-cache` is called every time.
