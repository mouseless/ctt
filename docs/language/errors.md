# Build errors

Every mistake below fails the build, pointing at the rule and, when it has one,
its reason. Bake goes on past a mistake, so one build reports them all. After a
syntax error it skips to the next `;` or block and reads on; a mistake found
once a statement is read whole (a `define` entry, an `import` missing its `;`, a
misplaced `!default`) skips nothing. Other sheets are read too; only an unclosed
string or comment ends its sheet. With any syntax error, bake stops before
checking what the sheets mean. Warnings use the same format: a development build
(`--mode development`, the default) reports them and goes on, and a production
build (`--mode production`) fails on them, as on errors.

```text
$ bake
main.bake:4:15: error: unknown annotation 'entty'
main.bake:5:17: error: unknown annotation 'dangeros'
```

- An unknown annotation, node, slot, kind, tier, level, function, setting,
  export, target or define kind name.
- An `import` or a `src` naming no file.
- A model file that isn't valid JSON, or a member without a name.
- A `define model` without a `define metamodel`.
- A metamodel `$ref` outside the document, other than `bake:annotations`.
- A kind named like something bake reserves (`member`, a pseudo-class).
- A reference or a link's `to` naming two members.
- `export` in an imported sheet.
- A function name that means nothing, or a plugin function named like a built-in
  one.
- A plugin that fails to start, to describe or register its functions, or to
  answer a call within the timeout; a call that fails.
- An order past its slot's bounds.
- A tier or level named `min`, `max`, `absolutemin`, `absolutemax`, `global` or
  `default`.
- A layer placed `before:` or `after:` a name no axis has: a warning, and the
  entry goes last.
- A rule reading an annotation that a rule in the same order slot adds later, or
  a property that one edits later: a warning. So is a build reading a property
  that a configure in its tier edits, since configures run after the tier's
  builds.
- A name defined as both a tier and a level.
- An annotation filter or pseudo-element (`.x([p])`, `:annotation(x[p])`,
  `::x([p])`) on a property the annotation doesn't declare.
- A `define relation` entry listing more than one annotation (`locatable: query,
  locator;`), a key repeated there, or an annotation in two relations.
- Text in a filter without quotes (`[name^=get]`): text is always quoted.
- A declaration editing a member's `name`, its id, its children or a reference,
  or a field its kind doesn't declare; a field's value of a type its metamodel
  `type` doesn't list, or `none` where it doesn't list `null`.
- An annotation property it doesn't declare, a value of the wrong type, or
  `none` on a non-nullable property.
- An annotation still missing a non-nullable property when the run ends.
- An `add` whose rule's element names no kind the annotation targets.
- An `x-ref` naming no kind.
- A node as an element in `annotations` or `relations`, or a kind as one in
  `slots` or `nodes`, where it's `:kind`.
- A `slots` path that doesn't end in a slot.
- A declaration other than `add` or `remove` in a rule that ends at a list slot,
  or any rule ending at a single slot: a single slot is filled from its owner.
- A short node name that's still ambiguous, without its `outer--` prefix.
- `> element` after a typed slot naming a type the slot can't hold.
- A typed slot given another node (`dialog-options: button;`).
- Numbers or names side by side (`page-sizes: 5 10;`): only texts join.
- A list of more than one item where one value is expected, at the rule, naming
  the member.
- A required slot with no node at its path: a warning; development builds render
  a missing-component placeholder.
- A non-nullable prop that no rule edits on a placed node.
- A list in brackets (`path: ["a", "b"];`); lists take commas only.
- `c(path, …)` outside `nodes`.
