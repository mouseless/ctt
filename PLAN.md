# Plan

This week's items, in order. The rest is in [ROADMAP.md](ROADMAP.md).

**Pick up here:** ctt: App Probe, the first run, on the user's go.

## ctt: App Probe

Does an AI deliver an enterprise app better by writing rules that cttt turns
into pages, or by writing Vue directly? Two camps grow the same small call
center app, one requirement at a time, over one growing API: the rulist, who has
ctt, and the purist. It lives in `misc/evals/app-probe/`.

### Run Tasks

The agents are subagents of this session, so the user can watch them. On the
user's go, Claude does the rest alone, the report included, and
removes each task as it's done. The user then closes the item or asks for a
rerun.

The product owner writes no item ahead: it's asked for the next only once both
camps have reported back and the item is closed.

- [ ] **The first run:** 12 items with Opus in every role, the results on the
  probe's page.
- [ ] **Two more runs:** whether the same camp wins again, as one run says
  little.

### Closing Tasks

- [ ] **What it showed:** a report to discuss, on the probe's page: the outcome
  item by item, and where each camp did better. Its gaps are proposed for the
  plan, and ROADMAP's ctt: Skills takes the rulist's guide as its second
  skill's start.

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
