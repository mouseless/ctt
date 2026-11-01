require "./spec_helper"

SPECS_ROOT       = Path[__DIR__].parent.parent / "specs"
IGNORED_FIXTURES = Set(String).new

ENTRY_SHEET = Bake::Project::ENTRY

def case_dirs : Array(Path)
  Dir.glob((SPECS_ROOT / "**" / ENTRY_SHEET).to_s)
    .map { |entry| Path[entry].parent }
    .sort!
end

def case_name(dir : Path) : String
  dir.relative_to(SPECS_ROOT).to_posix.to_s
end

def error_case?(dir : Path) : Bool
  File.exists?(dir / "error.txt") || File.exists?(dir / "error.json")
end

def project_in(dir : Path) : Bake::Project
  Bake::Project.new((dir / ENTRY_SHEET).to_s)
end

def run_case(dir : Path) : Bake::Baking::Result
  project_in(dir).run(relative_to: dir.to_s)
end

def expected_files(dir : Path) : Hash(String, JSON::Any)
  out_dir = dir / "out"

  Dir.glob((out_dir / "**" / "*").to_s)
    .select { |path| File.file?(path) }
    .to_h { |path| {Path[path].relative_to(out_dir).to_posix.to_s, JSON.parse(File.read(path))} }
end

# An export's file in out/, whatever path the sheet's export names.
EXPORT_FILES = {"model" => "model.json"}

# What the run exports, for each file the case expects.
def exports(run : Bake::Baking::Result, expected : Hash(String, JSON::Any)) : Hash(String, JSON::Any?)
  EXPORT_FILES.select { |_, file| expected.has_key?(file) }.to_h { |name, file| {file, run.export(name)} }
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

# `inspect.json`: entries of a command, how to match, and what's expected.
def inspections(dir : Path) : Array({Inquiry, JSON::Any})
  path = dir / "inspect.json"
  return [] of {Inquiry, JSON::Any} unless File.exists?(path)

  JSON.parse(File.read(path)).as_a.map { |entry| {inquiry(entry["command"].as_s), entry} }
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

def json_file(dir : Path, file : String) : JSON::Any
  JSON.parse(File.read(dir / file))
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
    fixture(dir) do
      expected = expected_files(dir)

      actual = exports(run_case(dir), expected)

      actual.should eq(expected)
    end

    inspections(dir).each do |asked, expectation|
      fixture(dir, "#{case_name(dir)} #{asked.command}") do
        actual = matching(answers_json(dir, asked), expectation)

        actual.should eq(expectation["expected"])
      end
    end

    if File.exists?(dir / "warnings.json")
      fixture(dir, "#{case_name(dir)} warnings.json") do
        warnings = project_in(dir).prepare(dir.to_s).program.warnings
        expectation = json_file(dir, "warnings.json")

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
    if File.exists?(dir / "error.json")
      fixture(dir) do
        error = expect_raises(Bake::Error) { run_case(dir) }
        expectation = json_file(dir, "error.json")

        actual = matching(JSON.parse(error.diagnostic.to_json), expectation)

        actual.should eq(expectation["expected"])
      end
    end

    next unless File.exists?(dir / "error.txt")

    fixture(dir, "#{case_name(dir)}, text") do
      expected = File.read(dir / "error.txt").chomp

      actual = expect_raises(Bake::Error) { run_case(dir) }

      actual.message.should eq(expected)
    end

    fixture(dir, "#{case_name(dir)}, styled") do
      expected = styled(File.read(dir / "error.styled.txt").chomp, dir)

      actual = cli(["--color", "always"], dir).errors.chomp

      actual.should eq(expected)
    end
  end
end
