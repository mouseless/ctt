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
....................................F...F.................FFFFF...FF...EF...F.FEE..F...........................F.....FF.F.FFF.

Failures:

  1) cttt check checks without loading the tree
     Failure/Error: checked.code.should eq(0)

       Expected: 0
            got: 1

Error:      # spec\cli\check_spec.cr:31

  2) cttt diagnostics links locations in the format CTT_HYPERLINK gives
     Failure/Error: actual.errors.should start_with("\e]8;;vscode://file#{cwd / "main.ctts"}:4:3\e\\")

       Expected:   "\e]8;;vscode://fileD%3A%5Ca%5Cctt%5Cctt%5Clang%5Cspecs%5C15-config%5C901-unknown-setting%5Cmain.ctts:4:3\e\\\e[1mmain.ctts:4:3:\e[22m\e]8;;\e\\ \e[31;1merror:\e[39;22m unknown setting 'out-dri'; did you mean 'out-dir'? [unknown-name]\n"
       to start with: "\e]8;;vscode://fileD:\\a\\ctt\\ctt\\lang\\specs\\15-config\\901-unknown-setting\\main.ctts:4:3\e\\"

Error:      # spec\cli\diagnostics_spec.cr:30

  3) cttt help prints a topic's doc
     Failure/Error: actual.output.should start_with("# Rule\n")

       Expected:   "# Rule\r\n" +
       "\r\n" +
       "> [!WARNING]\r\n" +
       ">\r\n" +
       "> Not built yet: `@error`.\r\n" +
       "\r\n" +
       "A rule transforms a tree, or maps the source into the target: its\r\n" +
       "selectors pick nodes, as CSS picks elements, and its\r\n" +
       "declarations give their attributes values. There are no `if`s:\r\n" +
       "types and other tests live in the selector.\r\n" +
       "\r\n" +
       "Values can call the standard library's functions, and map and\r\n" +
       "target rules have a page of their own, Target.\r\n" +
       "\r\n" +
       "`@source`, `@map` and `@target` hold the rules, an order\r\n" +
       "after the at-rule covering every rule inside, and a block holds declarations\r\n" +
       "and nested rules:\r\n" +
       "\r\n" +
       "```text\r\n" +
       "<rules> =\r\n" +
       "──┬─ @source ─┬──┬───────────┬── { ──┬──────────────┬── } ──▶\r\n" +
       "A reference link takes its target from below, as Rule ('cttt help rule') does,\r\n" +
       "and so does a shortcut one: 'cttt help export'.\r\n" +
       "\r\n" +
       "## Tables\r\n" +
       "\r\n" +
       "| Concept                 | What it is |\r\n" +
       "| ----------------------- | ---------- |\r\n" +
       "| tree ('cttt help tree') | JSON data  |\r\n" +
       "| plain                   | `no link`  |\r\n" +
       "\r\n" +
       "## Code and `snippets`\r\n" +
       "\r\n" +
       "Inline code, `@source`, keeps its backticks.\r\n" +
       "\r\n" +
       "<details>\r\n" +
       "<summary>The same, collapsed: <code>sample.ctts</code></summary>\r\n" +
       "\r\n" +
       "```cttl\r\n" +
       "@source { type { entity: auto; } }\r\n" +
       "```\r\n" +
       "\r\n" +
       "</details>\r\n" +
       "\r\n" +
       "<details>\r\n" +
       "<summary>And again: <code>other.ctts</code></summary>\r\n" +
       "\r\n" +
       "```cttl\r\n" +
       "@source { method { dangerous: auto; } }\r\n" +
       "```\r\n" +
       "\r\n" +
       "</details>\r\n" +
       "\r\n" +
       "```cttl\r\n" +
       "@source {\r\n" +
       "  type { entity: auto; }\r\n" +
       "\r\n" +
       "  method { dangerous: auto; }\r\n" +
       "}\r\n" +
       "```\r\n" +
       "\r\n" +
       "- A list item whose link, Layer ('cttt help layer'), takes it past the line's\r\n" +
       "  end once it is a command.\r\n" +
       "- A list item:\r\n" +
       "\r\n" +
       "  ```json\r\n" +
       "  { \"types\": [] }\r\n" +
       "  ```\r\n" +
       "\r\n" +
       "## Alerts\r\n" +
       "\r\n" +
       "> [!NOTE]\r\n" +
       ">\r\n" +
       "> A note, its second line\r\n" +
       "> aligned past the mark.\r\n" +
       "\r\n" +
       "> [!TIP]\r\n" +
       ">\r\n" +
       "> A tip, with `code`.\r\n" +
       "\r\n" +
       "> [!IMPORTANT]\r\n" +
       ">\r\n" +
       "> An important point, whose link to Layer ('cttt help layer') takes it past the\r\n" +
       "> line's end once it is a command.\r\n" +
       "\r\n" +
       "> [!WARNING]\r\n" +
       ">\r\n" +
       "> A warning.\r\n" +
       ">\r\n" +
       "> Its second paragraph.\r\n" +
       "\r\n" +
       "> [!CAUTION]\r\n" +
       ">\r\n" +
       "> A caution.\r\n" +
       "\r\n" +
       "---\r\n" +
       "\r\n" +
       "**Related:**\r\n" +
       "\r\n" +
       "- Rule ('cttt help rule')\r\n" +
       "- Functions ('cttt help function')\r\n"
            got: "# Sample\r\n" +
       "\r\n" +
       "A link in parentheses gives its command after a comma (Layer); one\r\n" +
       "in a sentence, as Sheet is, gives it in parentheses. A link\r\n" +
       "whose text names a file is the command alone: see cli.md, and\r\n" +
       "lang/. Any other keeps its text: cttl.ebnf.md,\r\n" +
       "a section and a site.\r\n" +
       "\r\n" +
       "A reference link takes its target from below, as [Rule][rule] does, and so does\r\n" +
       "a shortcut one: [export.md].\r\n" +
       "\r\n" +
       "## Tables\r\n" +
       "\r\n" +
       "| Concept         | What it is |\r\n" +
       "| --------------- | ---------- |\r\n" +
       "| tree | JSON data  |\r\n" +
       "| plain           | `no link`  |\r\n" +
       "\r\n" +
       "## Code and `snippets`\r\n" +
       "\r\n" +
       "Inline code, `@source`, keeps its backticks.\r\n" +
       "\r\n" +
       "<details>\r\n" +
       "<summary>The same, collapsed: <code>sample.ctts</code></summary>\r\n" +
       "\r\n" +
       "```css\r\n" +
       "@source { type { entity: auto; } }\r\n" +
       "```\r\n" +
       "\r\n" +
       "</details>\r\n" +
       "\r\n" +
       "<details>\r\n" +
       "<summary>And again: <code>other.ctts</code></summary>\r\n" +
       "\r\n" +
       "```css\r\n" +
       "@source { method { dangerous: auto; } }\r\n" +
       "```\r\n" +
       "\r\n" +
       "</details>\r\n" +
       "\r\n" +
       "```css\r\n" +
       "@source {\r\n" +
       "  type { entity: auto; }\r\n" +
       "\r\n" +
       "  method { dangerous: auto; }\r\n" +
       "}\r\n" +
       "```\r\n" +
       "\r\n" +
       "- A list item whose link, Layer, takes it past the line's end once\r\n" +
       "  it is a command.\r\n" +
       "- A list item:\r\n" +
       "\r\n" +
       "  ```json\r\n" +
       "  { \"types\": [] }\r\n" +
       "  ```\r\n" +
       "\r\n" +
       "## Alerts\r\n" +
       "\r\n" +
       "> [!NOTE]\r\n" +
       ">\r\n" +
       "> A note, its second line\r\n" +
       "> aligned past the mark.\r\n" +
       "\r\n" +
       "> [!TIP]\r\n" +
       ">\r\n" +
       "> A tip, with `code`.\r\n" +
       "\r\n" +
       "> [!IMPORTANT]\r\n" +
       ">\r\n" +
       "> An important point, whose link to Layer takes it past the line's\r\n" +
       "> end once it is a command.\r\n" +
       "\r\n" +
       "> [!WARNING]\r\n" +
       ">\r\n" +
       "> A warning.\r\n" +
       ">\r\n" +
       "> Its second paragraph.\r\n" +
       "\r\n" +
       "> [!CAUTION]\r\n" +
       ">\r\n" +
       "> A caution.\r\n" +
       "\r\n" +
       "---\r\n" +
       "\r\n" +
       "**Related:**\r\n" +
       "\r\n" +
       "- Rule\r\n" +
       "- Functions\r\n" +
       "\r\n" +
       "[rule]: rule.md\r\n" +
       "[export.md]: export.md\r\n"

Error:      # spec\help_spec.cr:20

 21) cttt help tells an agent what to read first, when needed and never

       Nil assertion failed (NilAssertionError)
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\nil.cr:113 in 'not_nil!'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\nil.cr:109 in 'not_nil!'
         from src\ctt\help.cr:303 in 'agent_index'
         from src\ctt\help.cr:95 in 'render'
         from src\ctt\cli.cr:547 in 'help_command'
         from src\ctt\cli.cr:95 in 'run'
         from spec\spec_helper.cr:19 in 'cli'
         from spec\cli\help_spec.cr:94 in '->'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\example.cr:50 in 'internal_run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\example.cr:38 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:20 in 'internal_run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:364 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:20 in 'internal_run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:173 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\dsl.cr:219 in 'execute_examples'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\dsl.cr:194 in '->'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\at_exit_handlers.cr:26 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:109 in 'exit'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:94 in 'main'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:178 in 'main'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\system\win32\wmain.cr:36 in 'wmain'
         from D:\a\_work\1\s\src\vctools\crt\vcstartup\src\startup\exe_common.inl:288 in '__scrt_common_main_seh'
         from C:\Windows\System32\KERNEL32.DLL +187702 in 'BaseThreadInitThunk'
         from C:\Windows\SYSTEM32\ntdll.dll +258747 in 'RtlUserThreadStart'


 22) cttt help keeps a row's continuation in the agents' table, with its row

       Nil assertion failed (NilAssertionError)
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\nil.cr:113 in 'not_nil!'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\nil.cr:109 in 'not_nil!'
         from src\ctt\help.cr:303 in 'agent_index'
         from src\ctt\help.cr:95 in 'render'
         from src\ctt\cli.cr:547 in 'help_command'
         from src\ctt\cli.cr:95 in 'run'
         from spec\spec_helper.cr:19 in 'cli'
         from spec\cli\help_spec.cr:157 in '->'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\example.cr:50 in 'internal_run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\example.cr:38 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:20 in 'internal_run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:364 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:20 in 'internal_run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:173 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\dsl.cr:219 in 'execute_examples'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\dsl.cr:194 in '->'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\at_exit_handlers.cr:26 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:109 in 'exit'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:94 in 'main'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:178 in 'main'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\system\win32\wmain.cr:36 in 'wmain'
         from D:\a\_work\1\s\src\vctools\crt\vcstartup\src\startup\exe_common.inl:288 in '__scrt_common_main_seh'
         from C:\Windows\System32\KERNEL32.DLL +187702 in 'BaseThreadInitThunk'
         from C:\Windows\SYSTEM32\ntdll.dll +258747 in 'RtlUserThreadStart'


 23) cttt help lists only the topics an agent opens, each titled from its agents' doc

       Nil assertion failed (NilAssertionError)
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\nil.cr:113 in 'not_nil!'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\nil.cr:109 in 'not_nil!'
         from src\ctt\help.cr:303 in 'agent_index'
         from src\ctt\help.cr:95 in 'render'
         from src\ctt\cli.cr:547 in 'help_command'
         from src\ctt\cli.cr:95 in 'run'
         from spec\spec_helper.cr:19 in 'cli'
         from spec\cli\help_spec.cr:164 in '->'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\example.cr:50 in 'internal_run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\example.cr:38 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:20 in 'internal_run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:364 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:20 in 'internal_run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\context.cr:173 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\dsl.cr:219 in 'execute_examples'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\spec\dsl.cr:194 in '->'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\at_exit_handlers.cr:26 in 'run'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:109 in 'exit'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:94 in 'main'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:178 in 'main'
         from D:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\system\win32\wmain.cr:36 in 'wmain'
         from D:\a\_work\1\s\src\vctools\crt\vcstartup\src\startup\exe_common.inl:288 in '__scrt_common_main_seh'
         from C:\Windows\System32\KERNEL32.DLL +187702 in 'BaseThreadInitThunk'
         from C:\Windows\SYSTEM32\ntdll.dll +258747 in 'RtlUserThreadStart'


Finished in 1.17 seconds
126 examples, 20 failures, 3 errors, 0 pending

Failed examples:

crystal spec spec\cli\check_spec.cr:24 # cttt check checks without loading the tree
crystal spec spec\cli\diagnostics_spec.cr:24 # cttt diagnostics links locations in the format CTT_HYPERLINK gives
crystal spec spec\cli\help_spec.cr:6 # cttt help prints a topic's doc
crystal spec spec\cli\help_spec.cr:13 # cttt help prints the agent version under an agent
crystal spec spec\cli\help_spec.cr:19 # cttt help prints the human version otherwise
crystal spec spec\cli\help_spec.cr:25 # cttt help prints the human version with --human under an agent
crystal spec spec\cli\help_spec.cr:31 # cttt help colours a doc with --color always
crystal spec spec\cli\help_spec.cr:59 # cttt help prints a person's topic under an agent with --human
crystal spec spec\cli\help_spec.cr:65 # cttt help prints what isn't built yet to an agent
crystal spec spec\cli\help_spec.cr:103 # cttt help prints the sections holding every word of --search, each under its topic
crystal spec spec\cli\help_spec.cr:135 # cttt help prints one section whole, however long
crystal spec spec\cli\help_spec.cr:149 # cttt help never reads a heading inside code as a section
crystal spec spec\cli\help_spec.cr:185 # cttt help carries every doc a topic stands for
crystal spec spec\cli\run_spec.cr:112 # cttt run reports a file it can't write at its export, instead of crashing
crystal spec spec\cli\search_paths_spec.cr:16 # cttt search paths searches CTT_LIB after --lib
crystal spec spec\cli\search_paths_spec.cr:30 # cttt search paths reads an absolute import path as is
crystal spec spec\fixtures_spec.cr:170 # Fixtures baked-coverage
crystal spec spec\help_spec.cr:8 # Ctt::Help converts a doc for people
crystal spec spec\help_spec.cr:12 # Ctt::Help styles a doc for people on a terminal
crystal spec spec\help_spec.cr:19 # Ctt::Help converts a doc for an agent
crystal spec spec\cli\help_spec.cr:93 # cttt help tells an agent what to read first, when needed and never
crystal spec spec\cli\help_spec.cr:156 # cttt help keeps a row's continuation in the agents' table, with its row
crystal spec spec\cli\help_spec.cr:163 # cttt help lists only the topics an agent opens, each titled from its agents' doc
```
**windows-11-arm**:
```text
....................................F...F.................FFFFF...FF...EF...F.FEE..F...........................F.....FF.F.FFF.

Failures:

  1) cttt check checks without loading the tree
     Failure/Error: checked.code.should eq(0)

       Expected: 0
            got: 1

Error:      # spec\cli\check_spec.cr:31

  2) cttt diagnostics links locations in the format CTT_HYPERLINK gives
     Failure/Error: actual.errors.should start_with("\e]8;;vscode://file#{cwd / "main.ctts"}:4:3\e\\")

       Expected:   "\e]8;;vscode://fileC%3A%5Ca%5Cctt%5Cctt%5Clang%5Cspecs%5C15-config%5C901-unknown-setting%5Cmain.ctts:4:3\e\\\e[1mmain.ctts:4:3:\e[22m\e]8;;\e\\ \e[31;1merror:\e[39;22m unknown setting 'out-dri'; did you mean 'out-dir'? [unknown-name]\n"
       to start with: "\e]8;;vscode://fileC:\\a\\ctt\\ctt\\lang\\specs\\15-config\\901-unknown-setting\\main.ctts:4:3\e\\"

Error:      # spec\cli\diagnostics_spec.cr:30

  3) cttt help prints a topic's doc
     Failure/Error: actual.output.should start_with("# Rule\n")

       Expected:   "# Rule\r\n" +
       "\r\n" +
       "> [!WARNING]\r\n" +
       ">\r\n" +
       "> Not built yet: `@error`.\r\n" +
       "\r\n" +
       "A rule transforms a tree, or maps the source into the target: its\r\n" +
       "selectors pick nodes, as CSS picks elements, and its\r\n" +
       "declarations give their attributes values. There are no `if`s:\r\n" +
       "types and other tests live in the selector.\r\n" +
       "\r\n" +
       "Values can call the standard library's functions, and map and\r\n" +
       "target rules have a page of their own, Target.\r\n" +
       "\r\n" +
       "`@source`, `@map` and `@target` hold the rules, an order\r\n" +
       "after the at-rule covering every rule inside, and a block holds declarations\r\n" +
       "and nested rules:\r\n" +
       "\r\n" +
       "```text\r\n" +
       "<rules> =\r\n" +
       "──┬─ @source ─┬──┬───────────┬── { ──┬──────────────┬── } ──▶\r\n" +
         from C:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:109 in 'exit'
         from C:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:94 in 'main'
         from C:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\main.cr:178 in 'main'
         from C:\a\_temp\crystal-1.22.2-true-undefined\src\crystal\system\win32\wmain.cr:36 in 'wmain'
         from D:\a\_work\1\s\src\vctools\crt\vcstartup\src\startup\exe_common.inl:288 in '__scrt_common_main_seh'
         from ???


Finished in 1.26 seconds
126 examples, 20 failures, 3 errors, 0 pending

Failed examples:

crystal spec spec\cli\check_spec.cr:24 # cttt check checks without loading the tree
crystal spec spec\cli\diagnostics_spec.cr:24 # cttt diagnostics links locations in the format CTT_HYPERLINK gives
crystal spec spec\cli\help_spec.cr:6 # cttt help prints a topic's doc
crystal spec spec\cli\help_spec.cr:13 # cttt help prints the agent version under an agent
crystal spec spec\cli\help_spec.cr:19 # cttt help prints the human version otherwise
crystal spec spec\cli\help_spec.cr:25 # cttt help prints the human version with --human under an agent
crystal spec spec\cli\help_spec.cr:31 # cttt help colours a doc with --color always
crystal spec spec\cli\help_spec.cr:59 # cttt help prints a person's topic under an agent with --human
crystal spec spec\cli\help_spec.cr:65 # cttt help prints what isn't built yet to an agent
crystal spec spec\cli\help_spec.cr:103 # cttt help prints the sections holding every word of --search, each under its topic
crystal spec spec\cli\help_spec.cr:135 # cttt help prints one section whole, however long
crystal spec spec\cli\help_spec.cr:149 # cttt help never reads a heading inside code as a section
crystal spec spec\cli\help_spec.cr:185 # cttt help carries every doc a topic stands for
crystal spec spec\cli\run_spec.cr:112 # cttt run reports a file it can't write at its export, instead of crashing
crystal spec spec\cli\search_paths_spec.cr:16 # cttt search paths searches CTT_LIB after --lib
crystal spec spec\cli\search_paths_spec.cr:30 # cttt search paths reads an absolute import path as is
crystal spec spec\fixtures_spec.cr:170 # Fixtures baked-coverage
crystal spec spec\help_spec.cr:8 # Ctt::Help converts a doc for people
crystal spec spec\help_spec.cr:12 # Ctt::Help styles a doc for people on a terminal
crystal spec spec\help_spec.cr:19 # Ctt::Help converts a doc for an agent
crystal spec spec\cli\help_spec.cr:93 # cttt help tells an agent what to read first, when needed and never
crystal spec spec\cli\help_spec.cr:156 # cttt help keeps a row's continuation in the agents' table, with its row
crystal spec spec\cli\help_spec.cr:163 # cttt help lists only the topics an agent opens, each titled from its agents' doc
Error: Process completed with exit code 1.
```
**macos-latest**: ok
**macos-15-intel**: ok

---

milestone: language maturization

---
