require "./spec_helper"

SPECS_ROOT       = Path[__DIR__].parent.parent / "specs"
IGNORED_FIXTURES = Set{
  "00-basics/001-add-annotation",
  "00-basics/002-import-sheet",
  "00-basics/003-member-paths",
  "00-basics/004-selector-list",
  "00-basics/005-line-comment",
  "00-basics/006-any-member",
  "00-basics/902-unknown-annotation",
  "00-basics/905-several-errors",
  "00-basics/907-unbuilt-selectors",
  "00-basics/908-order-syntax-errors",
  "01-annotations/001-missing-annotation",
  "01-annotations/002-annotation-properties",
  "01-annotations/003-edit-annotation",
  "01-annotations/004-multiple-annotation",
  "01-annotations/005-annotation-filter",
  "01-annotations/006-field-filters",
  "01-annotations/007-target",
  "01-annotations/008-required-later",
  "01-annotations/009-literals",
  "01-annotations/010-empty-declaration",
  "01-annotations/011-annotation-instance",
  "01-annotations/012-edit-instances",
  "01-annotations/013-attr-filter",
  "01-annotations/014-name-and-id",
  "01-annotations/901-unknown-property",
  "01-annotations/902-wrong-type",
  "01-annotations/903-missing-property",
  "01-annotations/904-null-property",
  "01-annotations/905-unknown-type",
  "01-annotations/906-bare-value",
  "01-annotations/907-wrong-target",
  "01-annotations/908-required-from-model",
  "01-annotations/909-unbuilt-values",
  "01-annotations/910-misplaced-declarations",
  "01-annotations/912-unknown-filter-property",
  "01-annotations/913-bracketed-list",
  "01-annotations/915-unbuilt-default",
  "01-annotations/916-unquoted-text",
  "03-slots/901-slot-selector",
  "03-slots/902-unbuilt-targets",
  "05-config/902-errors-across-blocks",
  "06-import/001-later-sheet-wins",
  "06-import/002-folder-glob",
  "06-import/003-nested-glob",
  "06-import/004-imported-once",
  "07-orders/001-later-tier-wins",
  "07-orders/002-override-level",
  "07-orders/003-positions",
  "07-orders/004-inherited-order",
  "07-orders/005-define-layer",
  "07-orders/006-config-default",
  "07-orders/007-global",
  "07-orders/008-unknown-neighbour",
  "07-orders/009-reads-later-add",
  "07-orders/010-reads-later-property",
  "07-orders/011-why-not-at-its-time",
  "07-orders/902-unknown-layer",
  "08-model/001-model-src",
  "08-model/002-other-metamodel",
  "08-model/003-merged-models",
  "08-model/005-field-truthiness",
  "08-model/006-references",
  "08-model/007-dotted-names",
  "08-model/008-annotation-in-reference",
  "08-model/009-field-names",
  "08-model/010-set-fields",
  "08-model/011-nested-reference",
  "08-model/903-unnamed-type",
  "08-model/904-unknown-kind",
  "08-model/907-outside-ref",
  "08-model/909-ambiguous-reference",
  "08-model/910-unknown-ref-kind",
  "09-export/001-export-model",
  "10-output/001-model-values",
  "10-output/002-overridden",
  "10-output/003-selector-list",
  "10-output/004-annotation-notes",
  "10-output/005-property-notes",
  "10-output/006-multiple",
  "10-output/007-nothing-matches",
  "10-output/008-warnings",
  "10-output/009-id-hint",
  "10-output/901-error-hint",
  "10-output/903-several-errors",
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

# What the run exports, for each export `export.yml` expects.
def exports(run : Bake::Baking::Result, expected : JSON::Any) : JSON::Any
  JSON::Any.new(expected.as_h.keys.to_h { |name| {name, run.export(name) || JSON::Any.new(nil)} })
end

# One inspect command, as cases write it: `bake inspect '<target>' [<name>]
# [--id] --why [--why-not]`, split as a shell would.
record Inquiry, command : String, target : String, subject : String?, id : Bool, questions : Array(String)

QUESTIONS = ["--why", "--why-not"]

def inquiry(command : String) : Inquiry
  words = Process.parse_arguments(command)
  raise "Not an inspect command: #{command}" unless words[0, 2] == ["bake", "inspect"]

  flags, positionals = words[2..].partition(&.starts_with?("--"))
  Inquiry.new(command, positionals[0], positionals[1]?, flags.includes?("--id"), QUESTIONS.select { |flag| flags.includes?(flag) })
end

# Each question's answer from the library, `--why`'s first as the CLI prints
# them, so cases don't depend on the CLI.
def answers(dir : Path, asked : Inquiry) : Array(Bake::Output::Answer)
  result = project_in(dir).run(relative_to: dir.to_s, traced: true)
  asked.questions.map do |flag|
    flag == "--why" ? result.ask_why(asked.target, asked.subject, id: asked.id) : result.ask_why_not(asked.target, asked.subject, id: asked.id)
  end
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

  answers(dir, asked).join("\n\n") { |answer| text.render(answer) }
end

# `inspect.yml`: entries of a command, how to match, and what's expected.
def inspections(dir : Path) : Array({Inquiry, JSON::Any})
  return [] of {Inquiry, JSON::Any} unless File.exists?(dir / "inspect.yml")

  expectations(dir, "inspect.yml").as_a.map { |entry| {inquiry(entry["command"].as_s), entry} }
end

def answers_json(dir : Path, asked : Inquiry) : JSON::Any
  JSON.parse(JSON.build { |json| json.array { answers(dir, asked).each { |answer| Bake::Output::AnswerJson.new(json).write(answer) } } })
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
    JSON::Any.new(want.keys.to_h { |key| {key, have.has_key?(key) ? trimmed(have[key], want[key]) : JSON::Any.new(nil)} })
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
    if File.exists?(dir / "export.yml")
      fixture(dir) do
        expectation = expectations(dir, "export.yml")

        actual = matching(exports(run_case(dir), expectation["expected"]), expectation)

        actual.should eq(expectation["expected"])
      end
    end

    inspections(dir).each do |asked, expectation|
      fixture(dir, "#{case_name(dir)} #{asked.command}") do
        if error = expectation["error"]?
          raised = expect_raises(Bake::Error) { answers(dir, asked) }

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
