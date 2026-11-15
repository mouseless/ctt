# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the OS check's next run. Every known Windows break is fixed
but unchecked there: the user reruns it and pastes what shows under Platform
runs.

## ctt: CI on Windows & Mac

Check cttt on Windows & Mac in CI: the build and the suite run there too, and what
breaks gets fixed.

Only a temp run is enough. Check from baked for the publish workflow. we won't
be adding win and mac to regular checks, but we'll require them in a release
branch before publishing. So take this work as a preparation of a publish
workflow as well. (The release will be github only for the moment).

### Plan, to settle at the next warm up

A draft: the tasks below get settled with the user before the first one starts.

A release ships six platforms, each a runner in the matrix:

| Platform              | Runner             |
| --------------------- | ------------------ |
| Linux x86_64 (static) | `ubuntu-latest`    |
| Linux arm64 (static)  | `ubuntu-24.04-arm` |
| Windows x86_64        | `windows-latest`   |
| Windows arm64         | `windows-11-arm`   |
| macOS arm64           | `macos-latest`     |
| macOS x86_64          | `macos-15-intel`   |

Risks the temp run settles: a static Linux arm64 build needs an arm64 Alpine
build of Crystal; Windows arm64 is a Crystal target since 1.14, less tested than
x64; arm runners were once public repos only, though GitHub's docs now list them
for private ones.

### Tasks

- [ ] Temp OS check: a temporary `os-checks.yml`, run by hand
      (`workflow_dispatch`), building and running the suite on every runner
      above. The user pushes and runs it and pastes the failures: `gh` is
      unauthenticated here and the repo private.
- [ ] Fixes: a task per breakage the run shows, specs first where behaviour
      changes. Linux and macOS pass; Windows fails alike on x64 and ARM:
  - [ ] `search_paths_spec`'s "searches CTT_LIB after --lib": its message from
        the next run; likely a location printed with `\`.
  - [ ] `98-output` inspect cases error on Windows: their message from the next
        run, as the second run's paste cut off before it.
- [ ] Publish workflow: `publish.yml` after baked's. A `release/*` pull request
      labelled "Publish" (the label removed on any other branch) reads the
      version from `tool/shard.yml`, skips if tag `v<version>` exists, runs the
      suite on each platform as the required gate, builds a release binary on
      each (`--no-debug`), and creates the GitHub release `v<version>` with
      them attached: an archive per platform holding the binary and `LICENSE`,
      `cttt-<version>-<platform>.tar.gz`, a `.zip` on Windows, plus
      `SHA256SUMS`.
- [ ] Cleanup: the temp workflow goes once `publish.yml` carries the OS checks.
- [ ] Install script: `curl ... | sh` (and a PowerShell twin) picking the
      platform's archive from the latest release, checking it against
      `SHA256SUMS`. Release assets of a private repo need a token, so it waits
      for the repo going public, as the next task does.
- [ ] System package managers: Homebrew, Scoop or winget, deb/rpm, each pulling
      from the release's archives; which ones get settled when the task starts.
      Not the dotnet and npm tools, "Packages" in [ROADMAP.md](ROADMAP.md).

### Platform runs

**ubuntu-latest**: ok
**ubuntu-24.04-arm**: ok
**windows-latest**:
```text
.........................................................................F.......F..................................F..F...E..EEEEE..E....E..E....................EFF..EFF..E..F.E....EF..FEF............EE............EEEE........EE......E..E..EEE..E..E..EEE..EE....EEEE..EE................EEE........E..........E..EE..............E..EE..EEEE......E..EEE....EEEE..E........EEE..EE..........E......EEEEEEE..EE..EE........EEEFF..E..E..E..EEE..E..EE..........EE..EE......EE.EEEE.E.EE.EE.EEEE.EEEE.EEE.EE.EEEE.EE.EEEE.EEE.EEEEEE..F.FFEE.FFFF.E.EE.E.EE........................................................................F.F.F...........FFF.

Failures:

  1) cttt help tells an agent what to read first, when needed and never
     Failure/Error: actual.output.should match(/^\| first +\| 'cttt help language' +\|/m)

       Expected: "cttt help <topic>\n" +
       "\n" +
       "| Read  | File                         | For                       |\n" +
       "| ----- | ---------------------------- | ------------------------- |\n" +
       "| first | `cttt help --search <words>` | before printing any whole |\n" +
       "|       |                              | topic                     |\n" +
       "\n" +
       "What isn't built fails with \"not supported yet\", so don't plan a sheet that must\n" +
       "run today around it.\n" +
       "\n" +
       "  language  Language\n" +
       "  cli       CLI\n" +
       "  inspect   Inspect\n" +
       "  examples  Examples\n" +
       "  unbuilt   Unbuilt\n"
       to match: /^\| first +\| 'cttt help language' +\|/m

Error:      # spec\cli\help_spec.cr:96

  2) cttt help keeps a row's continuation in the agents' table, with its row
     Failure/Error: actual.output.should contain("built, one full with the rest")

       Expected:   "cttt help <topic>\n" +
       "\n" +
       "| Read  | File                         | For                       |\n" +
       "| ----- | ---------------------------- | ------------------------- |\n" +
       "| first | `cttt help --search <words>` | before printing any whole |\n" +
       "|       |                              | topic                     |\n" +
       "\n" +
       "What isn't built fails with \"not supported yet\", so don't plan a sheet that must\n" +
       "run today around it.\n" +
       "\n" +
       "  language  Language\n" +
       "  cli       CLI\n" +
       "  inspect   Inspect\n" +
       "  examples  Examples\n" +
       "  unbuilt   Unbuilt\n"
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/003-selector-list cttt inspect source 'node#third::marked' --misses, styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses --limit 2
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses --limit 1000
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child' --misses --limit 1
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses --limit 2, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses, styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'node#order'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'held'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'node#order', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'held', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'node#order', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'held', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'node'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'tag'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'node', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'tag', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'node', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'tag', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node#missing'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::label' --misses
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::rank' --misses
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node#missing', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::label' --misses, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::rank' --misses, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node#missing', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::label' --misses, styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::rank' --misses, styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/009-id-hint cttt inspect source 'Customer > child' --id
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/009-id-hint cttt inspect source 'lower'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/010-untried-node cttt inspect source 'node#customer' --misses
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/010-untried-node cttt inspect source 'node#customer' --misses, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/010-untried-node cttt inspect source 'node#customer' --misses, styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/011-unchanged-removal cttt inspect source 'node#cancel::dangerous'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/011-unchanged-removal cttt inspect source 'node#cancel::dangerous', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/011-unchanged-removal cttt inspect source 'node#cancel::dangerous', styled
Error: Process completed with exit code 1.
```
**windows-11-arm**:
```text
.........................................................................F.......F..................................F..F...E..EEEEE..E....E..E....................EFF..EFF..E..F.E....EF..FEF............EE............EEEE........EE......E..E..EEE..E..E..EEE..EE....EEEE..EE................EEE........E..........E..EE..............E..EE..EEEE......E..EEE....EEEE..E........EEE..EE..........E......EEEEEEE..EE..EE........EEEFF..E..E..E..EEE..E..EE..........EE..EE......EE.EEEE.E.EE.EE.EEEE.EEEE.EEE.EE.EEEE.EE.EEEE.EEE.EEEEEE..F.FFEE.FFFF.E.EE.E.EE........................................................................F.F.F...........FFF.

Failures:

  1) cttt help tells an agent what to read first, when needed and never
     Failure/Error: actual.output.should match(/^\| first +\| 'cttt help language' +\|/m)

       Expected: "cttt help <topic>\n" +
       "\n" +
       "| Read  | File                         | For                       |\n" +
       "| ----- | ---------------------------- | ------------------------- |\n" +
       "| first | `cttt help --search <words>` | before printing any whole |\n" +
       "|       |                              | topic                     |\n" +
       "\n" +
       "What isn't built fails with \"not supported yet\", so don't plan a sheet that must\n" +
       "run today around it.\n" +
       "\n" +
       "  language  Language\n" +
       "  cli       CLI\n" +
       "  inspect   Inspect\n" +
       "  examples  Examples\n" +
       "  unbuilt   Unbuilt\n"
       to match: /^\| first +\| 'cttt help language' +\|/m

Error:      # spec\cli\help_spec.cr:96

  2) cttt help keeps a row's continuation in the agents' table, with its row
     Failure/Error: actual.output.should contain("built, one full with the rest")

       Expected:   "cttt help <topic>\n" +
       "\n" +
       "| Read  | File                         | For                       |\n" +
       "| ----- | ---------------------------- | ------------------------- |\n" +
       "| first | `cttt help --search <words>` | before printing any whole |\n" +
       "|       |                              | topic                     |\n" +
       "\n" +
       "What isn't built fails with \"not supported yet\", so don't plan a sheet that must\n" +
       "run today around it.\n" +
       "\n" +
       "  language  Language\n" +
       "  cli       CLI\n" +
       "  inspect   Inspect\n" +
       "  examples  Examples\n" +
       "  unbuilt   Unbuilt\n"
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/003-selector-list cttt inspect source 'node#third::marked' --misses, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/003-selector-list cttt inspect source 'node#second', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/003-selector-list cttt inspect source 'node#third::marked' --misses, styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses --limit 2
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses --limit 1000
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child' --misses --limit 1
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses --limit 2, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/004-mark-notes cttt inspect source 'child::dangerous' --misses, styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'node#order'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'held'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'node#order', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'held', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'node#order', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/005-child-node-notes cttt inspect source 'held', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'node'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'tag'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'node', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'tag', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'node', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/006-multiple cttt inspect source 'tag', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node#missing'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::label' --misses
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::rank' --misses
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node#missing', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::label' --misses, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::rank' --misses, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node#missing', styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::label' --misses, styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/007-nothing-matches cttt inspect source 'node::rank' --misses, styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/009-id-hint cttt inspect source 'Customer > child' --id
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/009-id-hint cttt inspect source 'lower'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/010-untried-node cttt inspect source 'node#customer' --misses
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/010-untried-node cttt inspect source 'node#customer' --misses, text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/010-untried-node cttt inspect source 'node#customer' --misses, styled
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/011-unchanged-removal cttt inspect source 'node#cancel::dangerous'
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/011-unchanged-removal cttt inspect source 'node#cancel::dangerous', text
crystal spec spec\fixtures_spec.cr:170 # Fixtures 98-output/011-unchanged-removal cttt inspect source 'node#cancel::dangerous', styled
Error: Process completed with exit code 1.
```
**macos-latest**: ok
**macos-15-intel**: ok

---

milestone: language maturization

---
