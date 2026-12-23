- **C.** A sheet of its own, `c/main.ctts`, outside `rules/` so E's run stays as
  it was. Every type gets a page, whose `component` may hold a node of any
  type; a rule gives it a query page. A query page holds a required `title`
  child node, and the title holds the page's `actions`, a list of buttons. Each
  updater method is a button in its type's page title's actions, in name order,
  sorted by a map rule, then Cancel's moved first. An updater is a
  method taking parameters, on a type that has properties. A button is labelled
  with its method's name, title-cased. Every button gets variant
  "primary" at a level named `theme`, placed before `base`. Mark Order's
  Cancel dangerous in this sheet. A dangerous method's button gets "danger",
  which wins over "primary". Declare the
  target schema the pages need in a `@target schema` block. Its map rules, a
  query page per type and the title's actions from the updaters, run live
  - then, with `cttt`: which methods are attached to Order's title actions? Give
    the command and the lines that answer it
  - and which variant does Cancel's button get, from which rule? Give the
    command and the lines that answer it

Run what you wrote and fix what `cttt` reports. Then report what was ambiguous
or missing, and your confidence.
