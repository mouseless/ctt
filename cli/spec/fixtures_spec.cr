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
  File.exists?(dir / "error")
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

WHY_COMMAND = /\A\$ bake (--why|--why-not) '([^']*)'(?: (\S+))?\z/

record WhyRun, flag : String, selector : String, extra : String?, expected : String do
  def args : Array(String)
    [flag, selector] + (extra.try { |arg| [arg] } || [] of String)
  end

  def name : String
    "#{flag} '#{selector}'#{extra.try { |arg| " #{arg}" }}"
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
  WhyRun.new(command[1], command[2], command[3]?, lines.join("\n").rstrip)
end

def cli_answer(dir : Path, why : WhyRun, color : String) : String
  cli(why.args + ["--color", color], dir).output.chomp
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

    why_runs(dir).each do |why|
      fixture(dir, "#{case_name(dir)} #{why.name}") do
        actual = cli_answer(dir, why, "never")

        actual.should eq(why.expected)
      end
    end

    why_runs(dir, "why.styled").each do |why|
      fixture(dir, "#{case_name(dir)} #{why.name}, styled") do
        actual = cli_answer(dir, why, "always")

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
    fixture(dir) do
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
