require "./spec_helper"

SPECS_ROOT       = Path[__DIR__].parent.parent / "specs"
IGNORED_FIXTURES = Set(String).new
# TEMP: the corpus is moving to the new syntax, case by case; a case runs once
# it's listed here, and baked-coverage once it moves too. Remove when all have.
MIGRATED = Set{
  "00-sheet/001-entry-sheet",
  "00-sheet/002-require",
  "00-sheet/003-later-sheet-wins",
  "00-sheet/004-folder-glob",
  "00-sheet/005-nested-glob",
  "00-sheet/006-required-once",
  "00-sheet/007-line-comment",
  "00-sheet/008-nested-require",
  "00-sheet/009-empty-glob",
  "00-sheet/010-backtick-names",
  "00-sheet/901-sheet-errors",
  "00-sheet/902-unclosed-rule",
  "00-sheet/903-unclosed-comment",
  "00-sheet/904-unclosed-string",
  "01-tree/001-id",
  "01-tree/002-ref-id",
  "01-tree/003-merging",
  "01-tree/004-undeclared-data",
  "01-tree/005-generated-id",
  "01-tree/006-missing-id",
  "01-tree/007-id-prefix",
  "01-tree/008-shadow-id",
  "01-tree/009-nested-generated-id",
  "01-tree/901-missing-schema",
  "01-tree/902-id-edited",
  "01-tree/903-tree-type-mismatch",
  "01-tree/904-missing-tree-file",
  "02-schema/001-schema-block",
  "02-schema/002-written-schema",
  "02-schema/003-kinds",
  "02-schema/004-declared-anywhere",
  "02-schema/005-node-lists",
  "02-schema/901-missing-semicolon",
  "02-schema/902-unknown-kind",
  "02-schema/903-misspelled-kind",
  "02-schema/904-many-kinds",
  "02-schema/905-own-defs",
  "02-schema/906-external-ref",
  "02-schema/907-id-not-string",
  "03-attribute/001-primitives",
  "03-attribute/002-required-later",
  "03-attribute/003-kindless-rule",
  "03-attribute/004-attribute-names",
  "03-attribute/005-values",
  "03-attribute/006-default",
  "03-attribute/007-auto",
  "03-attribute/008-list-values",
  "03-attribute/009-empty",
  "03-attribute/901-required-missing",
  "03-attribute/902-declaration-errors",
  "03-attribute/903-unknown-type",
  "03-attribute/904-too-many-values",
  "04-extension/001-mark",
  "04-extension/002-mark-filter",
  "04-extension/003-mark-across-sheets",
  "04-extension/004-mark-values",
  "04-extension/005-child-node",
  "04-extension/006-child-node-edit",
  "04-extension/007-child-node-filter",
  "04-extension/008-child-node-id",
  "04-extension/009-mark-list",
  "04-extension/010-file-marks",
  "08-selector/008-list-contains",
  "10-function/001-exclude",
  "10-function/902-exclude-errors",
  "04-extension/901-unknown-mark",
  "04-extension/903-bare-mark-list",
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
  if IGNORED_FIXTURES.includes?(case_name(dir)) || !MIGRATED.includes?(case_name(dir)) # TEMP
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
