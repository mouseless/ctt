# Plan

The item in progress, from the language maturization milestone of
[ROADMAP.md](ROADMAP.md).

**Pick up here:** the temp OS check's second run: the first run's breaks are
fixed (the umask spec skipped on Windows, every selector in case YAML quoted for
macOS's libyaml); each stopped its suite early, so the user reruns it and pastes
what shows next under Platform runs.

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
      each (`--no-debug`), and creates the GitHub release `v<version>` with
      them attached: an archive per platform holding the binary and `LICENSE`,
      `cttt-<version>-<platform>.tar.gz`, a `.zip` on Windows, plus
      `SHA256SUMS`.
- [ ] Cleanup: the temp workflow goes once `publish.yml` carries the OS checks;
      `regular-checks.yml` stays Linux only.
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
In spec\cli\run_spec.cr:97:18

 97 | umask = LibC.umask(0o002)
                   ^----
```
**windows-11-arm**:
```text
In spec\cli\run_spec.cr:97:18

97 | umask = LibC.umask(0o002)
^----
```
**macos-latest**:
```text
Unhandled exception: found unexpected ':' at line 37, column 39, while scanning a plain scalar at line 37, column 25 (YAML::ParseException)
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/pull_parser.cr:382:5 in 'raise'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/pull_parser.cr:139:7 in 'read_next'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/pull_parser.cr:252:5 in 'read'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/pull_parser.cr:231:5 in 'read_sequence_start'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:128:5 in 'parse_sequence'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:121:33 in 'parse_sequence'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:121:33 in 'parse_sequence'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:121:33 in 'parse_sequence'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:121:33 in 'parse_sequence'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:121:33 in 'parse_sequence'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:76:31 in 'parse_document'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:60:7 in 'parse'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core.cr:8:24 in 'parse'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml.cr:132:5 in 'parse'
from spec/fixtures_spec.cr:154:14 in 'expectations'
from spec/fixtures_spec.cr:93:3 in 'inspections'
from spec/fixtures_spec.cr:189:5 in '->'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/spec/context.cr:304:15 in 'describe'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/spec/methods.cr:20:5 in 'describe'
from spec/fixtures_spec.cr:174:1 in '__crystal_main'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/crystal/main.cr:174:5 in 'main_user_code'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/crystal/main.cr:160:7 in 'main'
from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/crystal/system/unix/main.cr:9:12 in 'main'
```
**macos-15-intel**:
```text
Unhandled exception: found unexpected ':' at line 37, column 39, while scanning a plain scalar at line 37, column 25 (YAML::ParseException)
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/pull_parser.cr:382:5 in 'raise'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/pull_parser.cr:139:7 in 'read_next'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/pull_parser.cr:252:5 in 'read'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/pull_parser.cr:231:5 in 'read_sequence_start'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:128:5 in 'parse_sequence'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:121:33 in 'parse_sequence'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:121:33 in 'parse_sequence'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:121:33 in 'parse_sequence'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:121:33 in 'parse_sequence'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core/parser.cr:64:15 in 'parse_mapping'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:97:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:121:33 in 'parse_sequence'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:95:7 in 'parse_node'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:76:31 in 'parse_document'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/parser.cr:60:7 in 'parse'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml/schema/core.cr:8:24 in 'parse'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/yaml.cr:132:5 in 'parse'
  from spec/fixtures_spec.cr:154:14 in 'expectations'
  from spec/fixtures_spec.cr:93:3 in 'inspections'
  from spec/fixtures_spec.cr:189:5 in '->'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/spec/context.cr:304:15 in 'describe'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/spec/methods.cr:20:5 in 'describe'
  from spec/fixtures_spec.cr:174:1 in '__crystal_main'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/crystal/main.cr:174:5 in 'main_user_code'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/crystal/main.cr:160:7 in 'main'
  from /Users/runner/work/_temp/crystal-1.22.2-true-undefined/src/crystal/system/unix/main.cr:9:12 in 'main'
  from /usr/lib/dyld in 'start'
```

---

milestone: language maturization

---
