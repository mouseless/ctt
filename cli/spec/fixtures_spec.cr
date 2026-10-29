require "./spec_helper"

SPECS_ROOT = Path[__DIR__].parent.parent / "specs"
# Pending until the redesign's foundation (PLAN.md, work order step 2).
IGNORED_FIXTURES = Set{
  "00-basics/001-add-annotation",
  "00-basics/003-member-paths",
  "00-basics/004-selector-list",
  "00-basics/902-unknown-annotation",
  "01-annotations/001-missing-annotation",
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
  "07-orders/902-unknown-layer",
  "08-model/001-model-src",
  "08-model/002-other-metamodel",
  "08-model/003-merged-models",
  "08-model/901-missing-model",
  "08-model/902-invalid-model",
  "08-model/903-unnamed-type",
  "08-model/904-unknown-kind",
  "09-export/001-export-model",
  "09-export/901-unknown-export",
  "09-export/902-export-in-import",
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
  File.exists?(dir / "error")
end

def project_in(dir : Path, emit : Set(String) = Set(String).new) : Bake::Project
  Bake::Project.new((dir / ENTRY_SHEET).to_s, emit)
end

def run_case(dir : Path, emit : Set(String) = Set(String).new) : Bake::Baking::Run
  project_in(dir, emit).run(relative_to: dir.to_s)
end

def expected_files(dir : Path) : Hash(String, JSON::Any)
  out_dir = dir / "out"

  Dir.glob((out_dir / "**" / "*").to_s)
    .select { |path| File.file?(path) }
    .to_h { |path| {Path[path].relative_to(out_dir).to_posix.to_s, JSON.parse(File.read(path))} }
end

# An export's file in out/, whatever path the sheet's export names.
EXPORT_FILES = {"model" => "model.json"}

def exports_for(expected : Hash(String, JSON::Any)) : Set(String)
  EXPORT_FILES.select { |_, file| expected.has_key?(file) }.keys.to_set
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
      project = project_in(dir, exports_for(expected))

      actual = project.run(relative_to: dir.to_s).files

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
