require "./spec_helper"

SPECS_ROOT       = Path[__DIR__].parent.parent / "specs"
IGNORED_FIXTURES = Set{
  "01-annotations/903-missing-property",
  "01-annotations/908-required-from-model",
  "10-output/901-error-hint",
}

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
  File.exists?(dir / "error") || File.exists?(dir / "error.json")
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

# `$ bake inspect '<selector>' [<name>] --why [--why-not]`
WHY_COMMAND = /\A\$ bake inspect '([^']*)'(?: ([a-z][a-z0-9.-]*))?((?: --why(?:-not)?)+)\z/

record WhyRun, selector : String, subject : String?, flags : Array(String), expected : String do
  def name : String
    "inspect '#{selector}'#{subject.try { |arg| " #{arg}" }} #{flags.join(" ")}"
  end
end

def why_runs(dir : Path, file : String = "why") : Array(WhyRun)
  path = dir / file
  return [] of WhyRun unless File.exists?(path)

  runs = [] of WhyRun
  command = nil.as(Regex::MatchData?)
  lines = [] of String
  File.read_lines(path).each do |line|
    if line.starts_with?("$ ")
      runs << why_run(command, lines) if command
      command = line.match(WHY_COMMAND) || raise "Unsupported line in #{path}: #{line}"
      lines = [] of String
    else
      lines << line
    end
  end

  runs << why_run(command, lines) if command

  runs
end

def why_run(command : Regex::MatchData, lines : Array(String)) : WhyRun
  WhyRun.new(command[1], command[2]?, command[3].split, lines.join("\n").rstrip)
end

# Answers from the library, so cases don't depend on command syntax.
def answer(dir : Path, why : WhyRun, styled : Bool) : String
  result = project_in(dir).run(relative_to: dir.to_s, traced: true)
  paint = Bake::Output::Paint.new(styled, dir)
  why.flags.join("\n\n") do |flag|
    raise "--why with a name needs inspect" if flag == "--why" && why.subject

    flag == "--why" ? result.why(why.selector, paint) : result.why_not(why.selector, why.subject, paint)
  end
end

# `inspect.json`: each answer asked again, compared as JSON values.
def asked(dir : Path) : Array({String, JSON::Any})
  path = dir / "inspect.json"
  return [] of {String, JSON::Any} unless File.exists?(path)

  JSON.parse(File.read(path)).as_a.map do |expected|
    name = "#{expected["question"]} '#{expected["selector"]}'#{expected["name"].as_s?.try { |subject| " #{subject}" }}"
    {name, expected}
  end
end

def ask(dir : Path, expected : JSON::Any) : JSON::Any
  result = project_in(dir).run(relative_to: dir.to_s, traced: true)
  selector = expected["selector"].as_s
  subject = expected["name"].as_s?
  answer = expected["question"] == "why" ? result.ask_why(selector) : result.ask_why_not(selector, subject)
  raise "why with a name needs inspect" if expected["question"] == "why" && subject

  JSON.parse(JSON.build { |json| Bake::Output::AnswerJson.new(json).write(answer) })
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

    asked(dir).each do |name, expected|
      fixture(dir, "#{case_name(dir)} #{name}") do
        actual = trimmed(ask(dir, expected), expected)

        actual.should eq(expected)
      end
    end

    if File.exists?(dir / "warnings.json")
      fixture(dir, "#{case_name(dir)} warnings.json") do
        warnings = project_in(dir).prepare(dir.to_s).program.warnings

        expected = json_file(dir, "warnings.json")

        actual = trimmed(JSON.parse(warnings.to_json), expected)

        actual.should eq(expected)
      end
    end

    why_runs(dir).each do |why|
      fixture(dir, "#{case_name(dir)} #{why.name}") do
        actual = answer(dir, why, false)

        actual.should eq(why.expected)
      end
    end

    why_runs(dir, "why.styled").each do |why|
      fixture(dir, "#{case_name(dir)} #{why.name}, styled") do
        actual = answer(dir, why, true)

        actual.should eq(styled(why.expected, dir))
      end
    end

    if File.exists?(dir / "warnings")
      fixture(dir, "#{case_name(dir)} warnings") do
        actual = warnings(copy_of(dir), [] of String)

        actual.should eq(File.read(dir / "warnings").chomp)
      end

      fixture(dir, "#{case_name(dir)} warnings, styled") do
        copy = copy_of(dir)

        actual = warnings(copy, ["--color", "always"])

        actual.should eq(styled(File.read(dir / "warnings.styled").chomp, copy))
      end
    end
  end

  case_dirs.select { |dir| error_case?(dir) }.each do |dir|
    if File.exists?(dir / "error.json")
      fixture(dir) do
        error = expect_raises(Bake::Error) { run_case(dir) }

        expected = json_file(dir, "error.json")

        actual = trimmed(JSON.parse(error.diagnostic.to_json), expected)

        actual.should eq(expected)
      end
    end

    next unless File.exists?(dir / "error")

    fixture(dir, "#{case_name(dir)}, text") do
      expected = File.read(dir / "error").chomp

      actual = expect_raises(Bake::Error) { run_case(dir) }

      actual.message.should eq(expected)
    end

    fixture(dir, "#{case_name(dir)}, styled") do
      expected = styled(File.read(dir / "error.styled").chomp, dir)

      actual = cli(["--color", "always"], dir).errors.chomp

      actual.should eq(expected)
    end
  end
end
