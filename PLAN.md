# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the first gap, G19, as a design talk: its sample of the
problem first, then the suggestion; specs come after it's settled.

Parked 2026-11-15 without a grammar probe run: since the last one, built
behaviour changed only in options no probe task reaches (`--version` added;
`--functions`, `--timeout` and `--skip-functions` removed) and in Windows
portability.

## ctt: Source Gaps

Settle in [lang/](lang/README.md) what the coverage check found for them, so
every domain and REST rule of
[misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md) can be written
to run. Built-in functions must be enough, REST-specific ones too: cttt has no
plugins (decided 2026-11-15).

- the gaps left (G19, G17, G6, G3, G14, G16 and G20) and question Q6 in its
  [README](misc/evals/baked-coverage/README.md#gaps), ordered there by how many
  waiting rules each holds back

---

milestone: language maturization

---
