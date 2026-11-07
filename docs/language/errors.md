# Build errors

Every mistake below fails the build, pointing at the rule and, when it has one,
its reason. Bake goes on past a mistake, so one build reports them all. After a
syntax error it skips to the next `;` or block and reads on; a mistake found
once a statement is read whole (a schema entry, a `@require` missing its `;`, a
misplaced `!default`) skips nothing. Other sheets are read too; only an unclosed
string or comment ends its sheet. With any syntax error, bake stops before
checking what the sheets mean. Warnings use the same format: a development build
(`--mode development`, the default) reports them and goes on, and a production
build (`--mode production`) fails on them, as on errors.

```text
$ bake
main.bake:4:15: error: unknown attribute 'entty' on type
main.bake:5:17: error: unknown attribute 'dangeros' on method
```

- An unknown at-rule, model, attribute, kind, tier, level, function or setting.
- A `@require`, or a path in `@import`, naming no file.
- A model file that isn't valid JSON, or a node without a name.
- A model with no schema.
- A schema `$ref` outside the document.
- A kind named like something bake reserves (a pseudo-class).
- A ref naming two nodes.
- `@export` in a required sheet.
- A function name that means nothing, or a call that fails.
- An order past its slot's bounds.
- A tier or level named `min`, `max`, `absolutemin`, `absolutemax`, `global` or
  `default`.
- A layer placed `before:` or `after:` a name no axis has: a warning, and the
  entry goes last.
- A rule reading a mark or a child node that a rule in the same order slot
  builds later, or an attribute that one edits later: a warning. So is a build
  reading a attribute that a configure in its tier edits, since configures run
  after the tier's builds.
- A name defined as both a tier and a level.
- An attribute filter on an attribute the node's kind doesn't declare.
- A role sharing the relation's name on the same kind
  (`extends: rel(type, extends)?`), or a far end's attribute of another type
  than the schema's.
- Text in a filter without quotes (`[name^=get]`): text is always quoted.
- A declaration editing a node's `name`, its id, its children or a ref, or a
  attribute its kind doesn't declare; a value of a type its attribute doesn't
  take, or `none` where the attribute isn't optional.
- A ref left `auto`.
- A required attribute without a default still empty when the run ends.
- A to-one given several nodes, at the rule, naming them, or a node of another
  kind.
- `.x` on a relation's side, where it's `..x`.
- A list in brackets (`path: ["a", "b"];`); lists take commas only.
- A list of more than one item where one value is expected, at the rule, naming
  the node.

> [!NOTE]
>
> **Gap: Fields a kind lacks.** Whether setting an attribute on a node whose
> kind lacks it is an error or skipped, as an annotation's `target:` skipped it.

> [!WARNING]
>
> **Gap: A required node left empty.** A required node attribute with no node:
> an error, as above, or a warning with a missing-component placeholder.
