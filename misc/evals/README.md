# Evals

AI evaluations of CTT, from its docs alone. Each folder's `README.md` says how
to run and score it and keeps a table of runs:

- [grammar-probe/](grammar-probe/README.md): how well, and at what cost, an
  agent learns `cttl` and uses `cttt` to check and debug its work.
- [app-probe/](app-probe/README.md): two camps growing the same app, one
  with cttt and one in Vue alone, scored on tokens, time and defects.
- [baked-coverage/](baked-coverage/README.md): baked's conventions as sheets,
  run as one more case of the suite.
- [bug-probe/](bug-probe/README.md): agents hunting everyday bugs in the code
  changed since a commit, each fixed as a case.
- [gate-probe/](gate-probe/README.md): agents comparing the language's pages
  with its corpus, each finding refuted before it's kept.
