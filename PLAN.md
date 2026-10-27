# Plan

Prototyping stage: no PRs yet, work comes from here.

## Next

- [ ] Decide the JSON shape of the input model (`.model.json`) and record it in
  [.agents/specific.md](.agents/specific.md)
- [ ] Decide the JSON shape of the baked output (`.baked.json`) and record it in
  [.agents/specific.md](.agents/specific.md)
- [ ] First fixture group (`00-basics`) and the minimal implementation behind it
- [ ] Hand-written tokenizer and recursive-descent parser following
  [docs/bake.ebnf](docs/bake.ebnf), grown fixture by fixture; syntax errors
  carry line and column for `.error` fixtures

## Later

- [ ] Crystal style rules in [.agents/generic.md](.agents/generic.md), as they
  get decided
- [ ] Decide the canonical GitHub repo and add it to
  [.agents/specific.md](.agents/specific.md)
- [ ] CI workflow (guillemets' is .NET-specific)
- [ ] Coverage: Crystal has no built-in tool; `kcov` is the usual route

## Outside this repo

- [ ] `setup-claudedev-sandbox.sh` in `cihandeniz/config-files` never makes
  top-level files group-writable (its `chmod -R g+rwX` only runs on
  directories), and `worktree_perms_ok` only checks directories, so a re-run
  doesn't notice either
