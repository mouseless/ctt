# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the temp OS check: `os-checks.yml` is written; the user
pushes it, runs it from the Actions tab and pastes the failures, which become
the fixes.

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
      changes. Likely on Windows: backslash paths, file permissions (the `0o666`
      group-write spec), CRLF line endings outside `lang/specs/`, the
      hyperlinks' file URLs.
- [ ] Publish workflow: `publish.yml` after baked's. A `release/*` pull request
      labelled "Publish" (the label removed on any other branch) reads the
      version from `tool/shard.yml`, skips if tag `v<version>` exists, runs the
      suite on each platform as the required gate, builds a release binary on
      each, and creates the GitHub release `v<version>` with them attached.
- [ ] Cleanup: the temp workflow goes once `publish.yml` carries the OS checks;
      `regular-checks.yml` stays Linux only.

---

milestone: language maturization

---
