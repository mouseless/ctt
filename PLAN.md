# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the start of this item: its steps, specs first.

## bake: Rename to CTT

The project's name becomes CTT: Cihan's Tricky Translator, CSS-like Tree
Transformer, Convention-based Typed Transducer and Cascading Two-pass Traverser,
every reading meant. Everything that carries the name today changes with it: the
repo, the docs' few mentions of it, and the binary, `cttt` (CTT Tool); and
sheets take `.ctt` and `.ctts` alike, the entry sheet `main.ctt` or `main.ctts`.
`.ctt` was MSN Messenger's contact list, defunct since 2013, so nothing current
claims it.

### Probe gaps

- [ ] the grammar probe's gaps, run 2026-11-13-7:
      - the agents' `language` doesn't name the codes for unquoted text in a
        declaration, `unquoted-text` too, nor for a declaration missing its `;`,
        `syntax-error`
      - a miss on an ID selector naming no node, `#order-lines`, gives no "did
        you mean" for the closest ID, `#order-line`; D found the typo by reading
        the expected ID

---

milestone: language maturization

---
