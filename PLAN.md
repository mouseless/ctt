# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the first gap, G19, as a design talk: its sample of the
problem first, then the suggestion; specs come after it's settled.

## ctt: Source Gaps

Settle in [lang/](lang/README.md) what the coverage check found for them, so
every domain and REST rule of
[misc/evals/baked-coverage/](misc/evals/baked-coverage/README.md) can be written
to run. Built-in functions must be enough, REST-specific ones too: cttt has no
plugins (decided 2026-11-15).

- the gaps left (G19, G17, G6, G3, G14, G16 and G20) and question Q6 in its
  [README](misc/evals/baked-coverage/README.md#gaps), ordered there by how many
  waiting rules each holds back

### Additional tasks

- [ ] `cttt --version` prints the version, `0.0.0` today, from `Ctt::VERSION`,
      which nothing prints yet. baked's tools need it to tell whether the
      `cttt` on the PATH is the version they pin. Specs first: a CLI spec and
      the option's row in [docs/cli.md](docs/cli.md) and its agents' version.

---

milestone: language maturization

---
