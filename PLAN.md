# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the publish workflow's first run: `publish.yml` is written,
untried; the user labels a `release/*` pull request "Publish", which releases
`v0.1.0` for real.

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

- [ ] Publish workflow: `publish.yml` after baked's. A `release/*` pull request
      labelled "Publish" (the label removed on any other branch) reads the
      version from `tool/shard.yml`, skips if tag `v<version>` exists, builds
      a release binary on each platform on its own (`--no-debug`), no specs as
      `regular-checks.yml` runs them, and creates the GitHub release
      `v<version>` with them attached: an archive per platform holding the
      binary and `LICENSE`, `cttt-<version>-<platform>.tar.gz`, a `.zip` on
      Windows, plus `SHA256SUMS`.
- [ ] Cleanup: the temp workflow goes once `regular-checks.yml` runs every
      platform ("ctt: First Release" in [ROADMAP.md](ROADMAP.md)).
- [ ] Install script: `curl ... | sh` (and a PowerShell twin) picking the
      platform's archive from the latest release, checking it against
      `SHA256SUMS`. Release assets of a private repo need a token, so it waits
      for the repo going public, as the next task does.
- [ ] System package managers: Homebrew, Scoop or winget, deb/rpm, each pulling
      from the release's archives; which ones get settled when the task starts.
      The dotnet and npm tools are baked's, never this repo's.

### Platform runs

---

milestone: language maturization

---
