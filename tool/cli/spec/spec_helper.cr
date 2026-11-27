require "spec"
require "file_utils"
require "yaml"
require "../src/ctt_cli"
require "../../write/spec/styled"

CLI_FIXTURES = Path[__DIR__].parent.parent.parent / "lang" / "specs"

agent_variables = Ctt::CLI::Agent::ENV_AGENTS + [Ctt::CLI::Agent::ENV_AGENT, Ctt::CLI::Agent::ENV_ANY_AGENT]
agent_variables.each { |name| ENV.delete(name) }

record CliResult, code : Int32, output : String, errors : String

def cli(args : Array(String), cwd : Path) : CliResult
  output = IO::Memory.new
  errors = IO::Memory.new
  code = Ctt::CLI.new(args, output, errors, cwd.to_s).run

  CliResult.new(code, output.to_s, errors.to_s)
end

SCRATCH_DIRS = [] of Path

Spec.after_suite { SCRATCH_DIRS.each { |dir| FileUtils.rm_rf(dir.to_s) } }

def scratch_dir : Path
  dir = Path[File.tempname("cttt-cli")]
  Dir.mkdir_p(dir)
  SCRATCH_DIRS << dir

  dir
end

def project_from(fixture : String) : Path
  root = scratch_dir
  project = root / "group" / "case"
  Dir.mkdir_p(project.parent)
  FileUtils.cp_r((CLI_FIXTURES / fixture).to_s, project.to_s)
  SHARED_FILES.each { |file| FileUtils.cp((CLI_FIXTURES / file).to_s, (root / file).to_s) }

  project
end

SHARED_FILES = ["source.schema.json", "target.schema.json", "layers.ctts"]

def project_with(sheet : String) : Path
  project = scratch_dir
  File.write(project / "main.ctts", sheet)

  project
end
