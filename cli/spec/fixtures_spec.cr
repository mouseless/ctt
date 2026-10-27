require "./spec_helper"

SPECS_ROOT       = Path[__DIR__].parent.parent / "specs"
IGNORED_FIXTURES = Set(String).new

CASE_MARKERS = ["rules", Bake::Project::FILE]

def case_dirs : Array(Path)
  CASE_MARKERS.flat_map { |marker| Dir.glob((SPECS_ROOT / "**" / marker).to_s) }
    .map { |marker| Path[marker].parent }
    .uniq
    .sort!
end

def case_name(dir : Path) : String
  dir.relative_to(SPECS_ROOT).to_posix.to_s
end

def error_case?(dir : Path) : Bool
  File.exists?(dir / "error")
end

def project_in(dir : Path, emit : Set(String) = Set(String).new) : Bake::Project
  bakefile = dir / Bake::Project::FILE
  return Bake::Project.load(bakefile, relative_to: dir.to_s) if File.exists?(bakefile)
  model = dir / "model.json"

  Bake::Project.new(rules: [(dir / "rules").to_s], model: File.exists?(model) ? model.to_s : nil, output: nil, emit: emit)
end

def run_case(dir : Path, emit : Set(String) = Set(String).new) : Bake::Run
  project_in(dir, emit).run(relative_to: dir.to_s)
end

def expected_files(dir : Path) : Hash(String, JSON::Any)
  out_dir = dir / "out"

  Dir.glob((out_dir / "**" / "*").to_s)
    .select { |path| File.file?(path) }
    .to_h { |path| {Path[path].relative_to(out_dir).to_posix.to_s, JSON.parse(File.read(path))} }
end

def emit_for(expected : Hash(String, JSON::Any)) : Set(String)
  Bake::OPT_IN_FILES.select { |_, file| expected.has_key?(file) }.keys.to_set
end

WHY_COMMAND = /\A\$ bake (--why|--why-not) '([^']*)'\z/

record WhyRun, flag : String, selector : String, expected : String

def why_runs(dir : Path) : Array(WhyRun)
  path = dir / "why"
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
  WhyRun.new(command[1], command[2], lines.join("\n").rstrip)
end

def answer(run : Bake::Run, why : WhyRun) : String
  why.flag == Bake::Run::WHY ? run.why(why.selector) : run.why_not(why.selector)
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
      project = project_in(dir, emit_for(expected))

      actual = project.run(relative_to: dir.to_s).files(project.emit)

      actual.should eq(expected)
    end

    why_runs(dir).each do |why|
      fixture(dir, "#{case_name(dir)} #{why.flag} '#{why.selector}'") do
        run = run_case(dir)

        actual = answer(run, why)

        actual.should eq(why.expected)
      end
    end
  end

  case_dirs.select { |dir| error_case?(dir) }.each do |dir|
    fixture(dir) do
      expected = File.read(dir / "error").chomp

      actual = expect_raises(Bake::Error) { run_case(dir) }

      actual.message.should eq(expected)
    end
  end
end
