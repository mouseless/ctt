# AGENTS.md

This file stays identical across every Crystal repo using this convention — it
only ever points elsewhere, the same way a build file refers out to other files
instead of holding everything itself. Read, in order:

1. [.agents/generic.md](.agents/generic.md) — general Crystal conventions and
   working habits. Reusable as-is across any Crystal repo.
2. [.agents/specific.md](.agents/specific.md) — this project's own conventions,
   structure, and status pointers.
3. [PLAN.md](PLAN.md) — the living *what's left* list; see
   [.agents/generic.md](.agents/generic.md).

All above are read on every cold start, the same as this file itself.
