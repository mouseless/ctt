require "./spec_helper"

SPECS_ROOT = Path[__DIR__].parent.parent / "specs"
# Cases still pending, each name removed once its case is green. TEMP: also
# every case not yet in the new syntax, and baked-coverage, until they move.
IGNORED_FIXTURES = Set{
  "04-extension/902-several-errors",
  "05-cross-link/001-ref",
  "05-cross-link/002-annotation-in-reference",
  "05-cross-link/002-nested-ref",
  "05-cross-link/003-escaped-ref",
  "05-cross-link/901-ambiguous-ref",
  "05-cross-link/902-unknown-ref-kind",
  "05-cross-link/903-ref-mismatch",
  "06-import/001-model-src",
  "06-import/901-missing-model",
  "06-import/902-invalid-model",
  "06-import/905-invalid-inline-model",
  "06-import/906-unknown-source-setting",
  "06-import/907-no-metamodel-file",
  "06-import/908-source-errors",
  "08-selector/001-member-paths",
  "08-selector/002-selector-list",
  "08-selector/003-any-member",
  "08-selector/004-annotation-filter",
  "08-selector/005-field-filters",
  "08-selector/006-attr-filter",
  "08-selector/007-attribute-truthiness",
  "08-selector/901-unknown-filter-property",
  "08-selector/902-unbuilt-comparisons",
  "08-selector/903-unbuilt-selectors",
  "08-selector/904-kind-as-pseudo",
  "09-declaration/001-empty-declaration",
  "09-declaration/901-bare-value",
  "09-declaration/902-unquoted-text",
  "09-declaration/903-bracketed-list",
  "09-declaration/904-misplaced-declarations",
  "10-function/901-unbuilt-values",
  "11-target/001-unbuilt-targets",
  "12-export/001-export-model",
  "12-export/901-unknown-export",
  "12-export/902-export-in-import",
  "12-export/903-unbuilt-exports",
  "13-layer/001-later-tier-wins",
  "13-layer/002-override-level",
  "13-layer/003-positions",
  "13-layer/004-inherited-order",
  "13-layer/005-define-layer",
  "13-layer/006-config-default",
  "13-layer/007-global",
  "13-layer/008-unknown-neighbour",
  "13-layer/009-reads-later-add",
  "13-layer/010-reads-later-property",
  "13-layer/011-reads-later-field",
  "13-layer/012-why-not-at-its-time",
  "13-layer/901-past-bounds",
  "13-layer/902-unknown-layer",
  "13-layer/903-reserved-name",
  "13-layer/904-layer-placement",
  "13-layer/905-layer-on-both-axes",
  "13-layer/906-order-syntax-errors",
  "13-layer/907-unbuilt-default",
  "15-config/901-unknown-setting",
  "15-config/902-errors-across-blocks",
  "15-config/903-unknown-target",
  "15-config/904-custom-property",
  "16-output/001-model-values",
  "16-output/002-overridden",
  "16-output/003-selector-list",
  "16-output/004-annotation-notes",
  "16-output/005-property-notes",
  "16-output/006-multiple",
  "16-output/007-nothing-matches",
  "16-output/008-warnings",
  "16-output/009-id-hint",
  "16-output/010-untried-member",
  "16-output/011-unchanged-removal",
  "16-output/901-error-hint",
  "16-output/902-did-you-mean",
  "16-output/903-several-errors",
  "baked-coverage",
}
# TEMP: baked's conventions as sheets, run like a case until the corpus holds
# them (evals/baked-coverage/README.md). Remove with the folder: this, its
# push in `case_dirs` and its name in `case_name`.
BAKED_COVERAGE = Path[__DIR__].parent.parent / "evals" / "baked-coverage"

ENTRY_SHEET = Bake::Project::ENTRY

def case_dirs : Array(Path)
  Dir.glob((SPECS_ROOT / "**" / ENTRY_SHEET).to_s)
    .map { |entry| Path[entry].parent }
    .sort!
    .push(BAKED_COVERAGE) # TEMP
end

def case_name(dir : Path) : String
  return "baked-coverage" if dir == BAKED_COVERAGE # TEMP

  dir.relative_to(SPECS_ROOT).to_posix.to_s
end

def error_case?(dir : Path) : Bool
  File.exists?(dir / "error.txt") || File.exists?(dir / "error.yml")
end

def project_in(dir : Path) : Bake::Project
  Bake::Project.new((dir / ENTRY_SHEET).to_s)
end

def run_case(dir : Path) : Bake::Baking::Result
  project_in(dir).run(relative_to: dir.to_s)
end

# The trees as the run leaves them, each one `tree.yml` expects, by name.
def trees(run : Bake::Baking::Result, expected : JSON::Any) : JSON::Any
  JSON::Any.new(expected.as_h.keys.to_h { |name| {name, run.export(name) || JSON::Any.new(nil)} })
end

# One inspect command, as cases write it: `bake inspect <target> '<selector>'
# [<property>] [--id] [--misses]`, split as a shell would; a rule's location
# takes no target.
record Inquiry, command : String, question : Bake::Output::Question

def inquiry(command : String) : Inquiry
  words = Process.parse_arguments(command)
  raise "Not an inspect command: #{command}" unless words[0, 2] == ["bake", "inspect"]

  flags, positionals = words[2..].partition(&.starts_with?("--"))
  target = positionals.shift unless positionals[0].matches?(/:\d+:\d+\z/)
  question = Bake::Output::Question.new(
    target,
    positionals[0],
    positionals[1]?,
    flags.includes?("--id"),
    flags.includes?("--misses"),
  )

  Inquiry.new(command, question)
end

# The answer from the library, as the CLI prints it, so cases don't depend on
# the CLI.
def answer(dir : Path, asked : Inquiry) : Bake::Output::Answer
  project_in(dir).run(relative_to: dir.to_s, traced: true).inspect(asked.question)
end

# A `.txt` transcript: `$ <command>` lines, each followed by its output.
def transcripts(dir : Path, file : String) : Array({Inquiry, String})
  path = dir / file
  return [] of {Inquiry, String} unless File.exists?(path)

  runs = [] of {Inquiry, String}
  File.read(path).split(/^\$ /m).reject(&.empty?).each do |block|
    command, _, output = block.partition('\n')
    runs << {inquiry(command), output.rstrip}
  end

  runs
end

def rendered(dir : Path, asked : Inquiry, styled : Bool) : String
  text = Bake::Output::AnswerText.new(Bake::Output::Paint.new(styled, dir))

  text.render(answer(dir, asked))
end

# `inspect.yml`: entries of a command, how to match, and what's expected.
def inspections(dir : Path) : Array({Inquiry, JSON::Any})
  return [] of {Inquiry, JSON::Any} unless File.exists?(dir / "inspect.yml")

  expectations(dir, "inspect.yml").as_a.map { |entry| {inquiry(entry["command"].as_s), entry} }
end

def answers_json(dir : Path, asked : Inquiry) : JSON::Any
  JSON.parse(JSON.build { |json| json.array { Bake::Output::AnswerJson.new(json).write(answer(dir, asked)) } })
end

# An expectation checks only what `expected` names, unless its `match` says
# `exact`.
def matching(actual : JSON::Any, expectation : JSON::Any) : JSON::Any
  match = expectation["match"]?.try(&.as_s)
  return trimmed(actual, expectation["expected"]) unless match
  raise "Unknown match '#{match}'" unless match == "exact"

  actual
end

# The actual JSON cut down to what the expected one names, so a case checks
# only what it's about: an object's other keys are left out, and an array's
# other items. Expected items match actual ones in order, each used once; an
# empty expected array means an empty one.
def trimmed(actual : JSON::Any, expected : JSON::Any) : JSON::Any
  if (have = actual.as_h?) && (want = expected.as_h?)
    JSON::Any.new(
      want.keys.to_h { |key| {key, have.has_key?(key) ? trimmed(have[key], want[key]) : JSON::Any.new(nil)} },
    )
  elsif (items = actual.as_a?) && (patterns = expected.as_a?)
    JSON::Any.new(patterns.empty? ? items : matched(items, patterns))
  else
    actual
  end
end

# Each expected item's match, the first after the previous one's. One that
# finds none shows the next unused item instead, usually the one meant, so a
# failure points at the field that differs.
def matched(have : Array(JSON::Any), want : Array(JSON::Any)) : Array(JSON::Any)
  start = 0
  want.map do |pattern|
    index = (start...have.size).find { |candidate| trimmed(have[candidate], pattern) == pattern } || start
    next JSON::Any.new("(missing)") unless have[index]?

    start = index + 1
    trimmed(have[index], pattern)
  end
end

# The diagnostics a failing case raises: its one error, or every error the
# stage collected.
def failure(dir : Path) : Array(Bake::Diagnostics::Diagnostic)
  run_case(dir)
  raise "expected the run to fail"
rescue error : Bake::Error
  [error.diagnostic]
rescue errors : Bake::Errors
  errors.errors.map(&.diagnostic)
end

# An expectation file, YAML read as the JSON values it holds.
def expectations(dir : Path, file : String) : JSON::Any
  JSON.parse(YAML.parse(File.read(dir / file)).to_json)
end

# Warnings come from a real run, in a copy of the case so it can write.
def warnings(copy : Path, args : Array(String)) : String
  cli(args, copy).errors.lines[...-1].join("\n")
end

def copy_of(dir : Path) : Path
  project_from(case_name(dir))
end

def fixture(dir : Path, name : String = case_name(dir), &block : Path ->)
  if IGNORED_FIXTURES.includes?(case_name(dir))
    pending(name) { }
  else
    it(name) { block.call(dir) }
  end
end

describe "Fixtures" do
  case_dirs.reject { |dir| error_case?(dir) }.each do |dir|
    if File.exists?(dir / "tree.yml")
      fixture(dir) do
        expectation = expectations(dir, "tree.yml")

        actual = matching(trees(run_case(dir), expectation["expected"]), expectation)

        actual.should eq(expectation["expected"])
      end
    end

    inspections(dir).each do |asked, expectation|
      fixture(dir, "#{case_name(dir)} #{asked.command}") do
        if error = expectation["error"]?
          raised = expect_raises(Bake::Error) { answer(dir, asked) }

          actual = trimmed(JSON.parse(raised.diagnostic.to_json), error)

          actual.should eq(error)
        else
          actual = matching(answers_json(dir, asked), expectation)

          actual.should eq(expectation["expected"])
        end
      end
    end

    if File.exists?(dir / "warnings.yml")
      fixture(dir, "#{case_name(dir)} warnings.yml") do
        warnings = project_in(dir).prepare(dir.to_s).program.warnings
        expectation = expectations(dir, "warnings.yml")

        actual = matching(JSON.parse(warnings.to_json), expectation)

        actual.should eq(expectation["expected"])
      end
    end

    transcripts(dir, "inspect.txt").each do |asked, expected|
      fixture(dir, "#{case_name(dir)} #{asked.command}, text") do
        actual = rendered(dir, asked, false)

        actual.should eq(expected)
      end
    end

    transcripts(dir, "inspect.styled.txt").each do |asked, expected|
      fixture(dir, "#{case_name(dir)} #{asked.command}, styled") do
        actual = rendered(dir, asked, true)

        actual.should eq(styled(expected, dir))
      end
    end

    if File.exists?(dir / "warnings.txt")
      fixture(dir, "#{case_name(dir)} warnings") do
        actual = warnings(copy_of(dir), [] of String)

        actual.should eq(File.read(dir / "warnings.txt").chomp)
      end

      fixture(dir, "#{case_name(dir)} warnings, styled") do
        copy = copy_of(dir)

        actual = warnings(copy, ["--color", "always"])

        actual.should eq(styled(File.read(dir / "warnings.styled.txt").chomp, copy))
      end
    end
  end

  case_dirs.select { |dir| error_case?(dir) }.each do |dir|
    if File.exists?(dir / "error.yml")
      fixture(dir) do
        expectation = expectations(dir, "error.yml")
        expected = expectation["expected"]
        diagnostics = JSON.parse(failure(dir).to_json).as_a
        diagnostics.size.should eq(expected.as_a?.try(&.size) || 1)

        actual = matching(expected.as_a? ? JSON::Any.new(diagnostics) : diagnostics.first, expectation)

        actual.should eq(expected)
      end
    end

    next unless File.exists?(dir / "error.txt")

    fixture(dir, "#{case_name(dir)}, text") do
      expected = File.read(dir / "error.txt").chomp

      actual = failure(dir).join('\n')

      actual.should eq(expected)
    end

    fixture(dir, "#{case_name(dir)}, styled") do
      expected = styled(File.read(dir / "error.styled.txt").chomp, dir)

      actual = cli(["--color", "always"], dir).errors.chomp

      actual.should eq(expected)
    end
  end
end
