# Evals

AI evaluations of CTT, from its docs alone. Each folder's `README.md` says how
to run and score it and keeps a table of runs:

- [grammar-probe/](grammar-probe/README.md): how well, and at what cost, an
  agent learns `cttl` and uses `cttt` to check and debug its work.
- [baked-coverage/](baked-coverage/README.md): baked's conventions as sheets,
  run as one more case of the suite.
- [bug-probe/](bug-probe/README.md): agents hunting everyday bugs in the code
  changed since a commit, each fixed as a case.
- [gate-probe/](gate-probe/README.md): agents comparing the language's pages
  with its corpus, each finding refuted before it's kept.

## The AI benchmark (draft)

Does an AI build UI better writing rules that cttt turns into `.page.json`, or
writing `.vue` directly? Same agent, same requirements, the same fixed backend
API, and real Vue pages at the end of both arms; run once target rules build
pages: the heavy probe.

- **Arms.** Rules: `docs/` and `lang/` in, sheets out, cttt emits pages. Direct:
  the component library in, `.vue` out.
- **Tasks.** First build of a few pages; cross-cutting changes ("every dangerous
  action confirms"); local changes; a model change.
- **Measures.** Tokens, tool calls, time; correctness against a reference;
  consistency across pages; lines touched per change.
- **Expectation.** Rules cost more up front (about 10,000 tokens to learn) and
  less per cross-cutting or model change.
- [grammar-probe/](grammar-probe/README.md) is its first half.
