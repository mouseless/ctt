require "./spec_helper"

SPECS_ROOT = Path[__DIR__].parent.parent / "lang" / "specs"
# Cases still pending, each name removed once its case is green.
IGNORED_FIXTURES = Set{
  "80-locale",
  "81-tabs",
  "82-families",
}

# TEMP: baked's conventions as sheets, run like a case until the corpus holds
# them (misc/evals/baked-coverage/README.md). Remove with the folder: this, its
# push in `case_dirs` and its name in `case_name`.
BAKED_COVERAGE = Path[__DIR__].parent.parent / "misc" / "evals" / "baked-coverage"

def case_dirs : Array(Path)
  Dir.glob((SPECS_ROOT / "**" / Ctt::Project::ENTRY).to_posix.to_s)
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

def project_in(dir : Path) : Ctt::Project
  Ctt::Project.new(Ctt::Project.entry_in(dir.to_s))
end

def run_case(dir : Path) : Ctt::Transforming::Result
  project_in(dir).run(relative_to: dir.to_s)
end

# The trees as the run leaves them, each one `tree.yml` expects, by name.
def trees(run : Ctt::Transforming::Result, expected : JSON::Any) : JSON::Any
  JSON::Any.new(expected.as_h.keys.to_h { |name| {name, run.export(name) || JSON::Any.new(nil)} })
end

# One inspect command, as cases write it: `cttt inspect <pass> '<selector>'
# [--id] [--misses] [--limit <lines>]`, split as a shell would; a rule's
# location stands in for the selector.
record Inquiry, command : String, question : Ctt::Output::Question, extra : Bool = false,
  limit : Int32 = Ctt::Output::Explainer::LIMIT

def inquiry(command : String) : Inquiry
  # A `$` line is a POSIX shell's on every OS, single quotes included.
  words = Process.parse_arguments_posix(command)
  raise "Not an inspect command: #{command}" unless words[0, 2] == ["cttt", "inspect"]

  words = words[2..]
  limit = words.index("--limit").try { |at| words.delete_at(at, 2)[1].to_i }
  narrowed = words.index("--misses").try do |at|
    words.delete_at(at + 1) if words[at + 1]?.try { |next_word| !next_word.starts_with?("--") }
  end
  flags, positionals = words.partition(&.starts_with?("--"))
  target = positionals.shift
  question = Ctt::Output::Question.new(
    target,
    positionals[0],
    flags.includes?("--id"),
    flags.includes?("--misses"),
    narrowed,
  )

  Inquiry.new(command, question, positionals.size > 1, limit || Ctt::Output::Explainer::LIMIT)
end

# The answer from the library, as the CLI prints it, so cases don't depend on
# the CLI.
def answer(dir : Path, asked : Inquiry) : Ctt::Output::Answer
  # The CLI's own rule: one selector, its `::x` the attribute asked about.
  raise "One selector, its ::x the attribute: #{asked.command}" if asked.extra

  project_in(dir).run(relative_to: dir.to_s, traced: true).inspect(asked.question, asked.limit)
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
  text = Ctt::Output::AnswerText.new(Ctt::Output::Paint.new(styled, dir))

  text.render(answer(dir, asked))
end

# `inspect.yml`: entries of a command, how to match, and what's expected.
def inspections(dir : Path) : Array({Inquiry, JSON::Any})
  return [] of {Inquiry, JSON::Any} unless File.exists?(dir / "inspect.yml")

  expectations(dir, "inspect.yml").as_a.map { |entry| {inquiry(entry["command"].as_s), entry} }
end

def answers_json(dir : Path, asked : Inquiry) : JSON::Any
  JSON.parse(JSON.build { |json| json.array { Ctt::Output::AnswerJson.new(json).write(answer(dir, asked)) } })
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

def failure(dir : Path) : Array(Ctt::Diagnostics::Diagnostic)
  run_case(dir)

  raise "expected the run to fail"
rescue error : Ctt::Error
  [error.diagnostic]
rescue errors : Ctt::Errors
  errors.warnings + errors.errors.map(&.diagnostic)
end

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

# Each `inspect.yml` entry: its answer, or the error it raises.
def inspect_fixtures(dir : Path) : Nil
  inspections(dir).each do |asked, expectation|
    fixture(dir, "#{case_name(dir)} #{asked.command}") do
      if error = expectation["error"]?
        raised = expect_raises(Ctt::Error) { answer(dir, asked) }

        actual = trimmed(JSON.parse(raised.diagnostic.to_json), error)

        actual.should eq(error)
      else
        actual = matching(answers_json(dir, asked), expectation)

        actual.should eq(expectation["expected"])
      end
    end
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
    else
      # A case with no error file expects the run to pass.
      fixture(dir, "#{case_name(dir)} runs") { run_case(dir) }
    end

    inspect_fixtures(dir)

    if File.exists?(dir / "warnings.yml")
      fixture(dir, "#{case_name(dir)} warnings.yml") do
        warnings = project_in(dir).prepare(dir.to_s).program.warnings
        expectation = expectations(dir, "warnings.yml")

        actual = matching(JSON.parse(warnings.to_json), expectation)

        actual.should eq(expectation["expected"])
      end
    elsif !File.exists?(dir / "warnings.txt")
      # A case with no warnings file expects none.
      fixture(dir, "#{case_name(dir)} no warnings") do
        warnings = project_in(dir).prepare(dir.to_s).program.warnings

        warnings.map(&.to_s).should be_empty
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
    # Inspect answers a run failing only at its end, so an error case asks
    # too.
    inspect_fixtures(dir)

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

      paint = Ctt::Output::Paint.new(false, dir)
      actual = failure(dir).join('\n') { |shown| Ctt::Output::DiagnosticText.render(shown, paint) }

      actual.should eq(expected)
    end

    fixture(dir, "#{case_name(dir)}, styled") do
      expected = styled(File.read(dir / "error.styled.txt").chomp, dir)

      actual = cli(["--color", "always"], dir).errors.chomp

      actual.should eq(expected)
    end
  end
end
