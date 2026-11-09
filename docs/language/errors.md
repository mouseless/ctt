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

- An unknown at-rule, tree, attribute, kind, tier, level, function or setting.
- A `@require`, or a path in `@import`, naming no file.
- A tree file that isn't valid JSON, or a node without a name.
- A tree with no schema.
- A schema `$ref` outside the document.
- A ref naming two nodes.
- `@export` in a required sheet.
- A function name that means nothing, or a call that fails.
- An order past its level's bounds.
- A tier or level named `min`, `max`, `absolutemin`, `absolutemax`, `global` or
  `default`.
- A layer's `index` `after()` or `before()` a name no axis has: a warning, and
  the entry goes last.
- A rule reading a mark or a child node that a rule at the same order builds
  later, or an attribute that one edits later: a warning, at the filter, as the
  rule never sees it. So is a build reading an attribute that a configure in its
  tier edits, since configures run after the tier's builds:

  ```text
  reads .entity, which rules/domain.bake:9:3 marks later at the same order
  reads rank, which rules/base.bake:4:3 edits after this build, in the configure phase; build it in a later tier
  ```
- A name defined as both a tier and a level.
- An attribute filter on an attribute the node's kind doesn't declare.
- A role sharing the relation's name on the same kind
  (`extends: rel(type, extends)?`), or a far end's attribute of another type
  than the schema's.
- Text in a filter without quotes (`[id^=get]`): text is always quoted.
- A declaration editing a node's ID, or an attribute its kind doesn't declare; a
  value of a type its attribute doesn't take, or `none` where the attribute
  isn't optional.
- A list item given an ID another item of the list already has.
- A ref left `auto`.
- A required attribute without a default still empty when the run ends.
- A to-one given several nodes, at the rule, naming them, or a node of another
  kind.
- `.x` on a relation's side, where it's `..x`.
- `:has()` or `~` on a target node.
- `&` twice in a selector.
- A kind filter on a source node, `select()` included.
- A list in brackets (`path: ["a", "b"];`); lists take commas only.
- JSON given to an attribute not typed `json`.
- A list of more than one item where one value is expected, at the rule, naming
  the node.
