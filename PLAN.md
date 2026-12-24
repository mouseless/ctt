# Plan

This week's items, in order. The rest is in [ROADMAP.md](ROADMAP.md).

**Pick up here:** ctt: App Probe, the two copies side by side.

## ctt: App Probe

Does an AI deliver an enterprise app better by writing rules that cttt turns
into pages, or by writing Vue directly? Two camps grow the same small call
center app, one requirement at a time, over one growing API: the rulist, who has
ctt, and the purist. It lives in `misc/evals/app-probe/`.

### Start Tasks

The app both camps start from: customers and tickets, each with a list and a
detail page, and a form that opens a ticket. Both copies look and behave alike.

- [ ] **The two copies side by side:** the same script opens every page of both
  and finds the same texts, actions and requests; the user reviews both, as a
  tidy copy against a messy one would decide the winner.

### Agent Tasks

- [ ] **The camps' guides:** how each works, in its own folder, equally good.
  - [ ] the rulist's: ask first what an item says of every page, type or
    action of a kind, and write it in the three layers: reuse a mark, else add
    one, and a target rule only for a new UI mark; a one-off gives a UI mark to
    the one page or action it names; a second one-off of a kind becomes a
    semantic mark; reread the sheets before handing over, merging what repeats
  - [ ] the purist's: the same care with shared components and composables
  - [ ] each folder a git repository of its own, so a camp can diff its work,
    as the rulist does its pages, and never sees this one's history
- [ ] **The product owner's and the backend agent's prompts:** the product owner
  grows a call center's daily work from what the app still lacks, as its users
  would ask for it. The backend agent never tells a camp what's coming.
- [ ] **The scoring script:** each item's tokens, requests, time and defects
  from the transcripts, any read outside a camp's folder, and the rulist's
  rules against its overrides, those that name one page, type or action.

### Run Tasks

Each waits for the user's go, as it starts agents.

- [ ] **A trial of two items:** checks the steps, the servers, the product
  owner's browser and the scores. Its result isn't kept.
- [ ] **The first run:** 12 items with Opus in every role, the results on the
  probe's page.
- [ ] **Two more runs:** whether the same camp wins again, as one run says
  little.

### Closing Tasks

- [ ] **What it showed:** the outcome on the probe's page, item by item, where
  each camp did better. Its gaps are proposed for the plan, and ROADMAP's
  ctt: Skills takes the rulist's guide as its second skill's start.

---

milestone: target specifics

---

## ctt: Performance Gate

Any run under 100 ms on the reference machine (i9-11900H, 8 cores / 16 threads,
32 GB) for a mid-size project (size to pin down); measurements and the ideas
still to try are in [docs/speed.md](docs/speed.md), the target's memoized
subtrees and content-addressed exports first.

- GC off for a one-shot run, on in guest mode, a memory ceiling turning it back
  on as a big project's memory grows unbounded: on B (2026-12-02,
  `GC_DONT_GC=1`), nodes built on 10,000 types saved 46 ms of 476 for 652 MB
  against 407, and on 1,000 types nothing, for 71 MB against 47.
- compact output: an export written without indentation, how a sheet asks for it
  to settle; writing took 130 ms of a 40 MB pretty-printed export's run
  ([docs/speed.md](docs/speed.md#still-to-come))
- compiled sheets kept between runs, as binary, a changed sheet alone compiled
  again; compiling's smaller leads and parsing with it
  ([docs/speed.md](docs/speed.md#still-to-come))
- additional: Incremental Evaluation
  - Between runs, coarse to fine: per file, per page, per node
    ([docs/speed.md](docs/speed.md#incremental-evaluation)).
- additional: [Computed Attributes](#ctt-computed-attributes), if an attribute
  every node stores costs a run more than reading it on demand would.

## ctt: First Release

- Move the repo to `mouseless` and make it public, then change every
  `cihandeniz/ctt` reference to `mouseless/ctt`: the install scripts, the
  README's commands, `.agents/specific.md`. The Makefile's
  `cihandeniz/config-files` and local paths such as the nvim README's stay.
- Uncomment the five platforms in `regular-checks.yml`'s Pick Platforms, so
  `main` and `release/*` build and test on every platform a release ships;
  other branches stay on Linux x86_64.
- Delete `os-checks.yml`, the check run by hand on picked platforms, once
  `regular-checks.yml` runs them all.
- Once the repo is public, the scripts in `misc/install/` download with `curl`
  and `Invoke-WebRequest` only: drop their `gh` path, and fetch the script with
  `curl ... | sh` and `irm ... | iex` in `README.md` and
  [docs/tool.md](docs/tool.md#install) instead of `gh api`.
- A Nuxt docs site at `ctt.mouseless.codes`, as baked has, deployed the way
  mouseless.org is, not to GitHub Pages; baked's site moves the same way. A
  `.theme/` generates it from `docs/` and `lang/` (`npm run
  generate:production`), and on each release `publish.yml` uploads
  `.theme/.output/public` over SFTP to `/var/www/ctt.mouseless.codes` on the
  server, removing files no longer there (mouseless.org's `deploy.yml` uses
  `wangyucode/sftp-upload-action`, its password in a secret).
  - user's note: ask for a logo that discussed in another session
  - keep the website very simple (like vim's, go's or crystal's page)
    - except that use mouseless brand
- To discuss when the time comes: how CI logs into the server, for this site
  and the apt repository alike: as mouseless.org does, `root` with a password,
  or with an SSH deploy key limited to the upload folders.

---

milestone: product maturization

---
