require "spec"
require "file_utils"
require "yaml"
require "../src/ctt_cli"
require "../../write/spec/styled"
require "./sheets"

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

def project_of(files : Hash(String, String)) : Path
  project = scratch_dir
  files.each do |path, text|
    Dir.mkdir_p((project / path).parent)
    File.write(project / path, text)
  end

  project
end

def project_with(sheet : String) : Path
  project_of({"main.ctts" => sheet})
end

def export_project(folder : String = ".") : Path
  project_of({"#{folder}/main.ctts" => EXPORT_SHEET, "#{folder}/sheets/exports.ctts" => EXPORTS_SHEET})
end
