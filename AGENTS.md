# AGENTS.md

This file stays identical across every Crystal repo using this convention — it
only ever points elsewhere, the same way a build file refers out to other files
instead of holding everything itself. Read, in order:

1. [.agents/generic.md](.agents/generic.md) — working habits, docs and
   tracking. Reusable as-is across any repo.
2. [.agents/crystal.md](.agents/crystal.md) — Crystal code style and gotchas.
   Reusable as-is across any Crystal repo.
3. [.agents/specific.md](.agents/specific.md) — this project's own conventions,
   structure, and status pointers.
4. [PLAN.md](PLAN.md) — the item in progress and where to pick it up; see
   [.agents/generic.md](.agents/generic.md).

All above are read on every cold start, the same as this file itself.
[ROADMAP.md](ROADMAP.md), the backlog, is read when picking or proposing the
next item.
