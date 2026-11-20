require "spec"
require "colorize"
require "file_utils"
require "uri"
require "yaml"
require "../src/ctt"

CLI_FIXTURES = Path[__DIR__].parent.parent / "lang" / "specs"

# Specs run the same inside an agent as outside: none of the variables that
# switch on --agent are set unless a spec sets them.
agent_variables = Ctt::CLI::Agent::ENV_AGENTS + [Ctt::CLI::Agent::ENV_AGENT, Ctt::CLI::Agent::ENV_ANY_AGENT]
agent_variables.each { |name| ENV.delete(name) }

record CliResult, code : Int32, output : String, errors : String

def cli(args : Array(String), cwd : Path) : CliResult
  output = IO::Memory.new
  errors = IO::Memory.new
  code = Ctt::CLI.new(args, output, errors, cwd.to_s).run

  CliResult.new(code, output.to_s, errors.to_s)
end

# Every scratch folder a spec made, removed once the suite ends.
SCRATCH_DIRS = [] of Path

Spec.after_suite { SCRATCH_DIRS.each { |dir| FileUtils.rm_rf(dir.to_s) } }

def scratch_dir : Path
  dir = Path[File.tempname("cttt-cli")]
  Dir.mkdir_p(dir)
  SCRATCH_DIRS << dir

  dir
end

# A copy of a case, two folders deep like in lang/specs/, next to the files cases
# share (the schema, the order cases' layers).
def project_from(fixture : String) : Path
  root = scratch_dir
  project = root / "group" / "case"
  Dir.mkdir_p(project.parent)
  FileUtils.cp_r((CLI_FIXTURES / fixture).to_s, project.to_s)
  SHARED_FILES.each { |file| FileUtils.cp((CLI_FIXTURES / file).to_s, (root / file).to_s) }

  project
end

SHARED_FILES = ["source.schema.json", "layers.ctts"]

def project_with(sheet : String) : Path
  project = scratch_dir
  File.write(project / "main.ctts", sheet)

  project
end

# Expected styled output is written as markup, `[red bold]error:[/]`, and
# rendered here into the ANSI codes a colour terminal gets. `[[` and `]]` are
# literal brackets. `link` makes a `file:line:col` location, relative to
# `base`, a terminal hyperlink to the file.
STYLED_SPAN = /\[([a-z -]+)\](.*?)\[\/\]/
LOCATION    = /\A(.+?)(?::\d+:\d+)?:?\z/
# Where literal brackets wait while spans are read.
LITERAL_OPEN  = "\u0001"
LITERAL_CLOSE = "\u0002"

def styled(markup : String, base : Path) : String
  # Literal brackets step aside first, so `[[path]]` never reads as a span.
  escaped = markup.gsub("[[", LITERAL_OPEN).gsub("]]", LITERAL_CLOSE)

  escaped.gsub(STYLED_SPAN) { style($2, $1.split, base) }.gsub(LITERAL_OPEN, "[").gsub(LITERAL_CLOSE, "]")
end

def style(text : String, names : Array(String), base : Path) : String
  styled = text.colorize
  linked = false
  names.each do |name|
    if name == "link"
      linked = true
      next
    end

    styled = case name
             when "bold"       then styled.bold
             when "dim"        then styled.mode(:dim)
             when "italic"     then styled.italic
             when "strike"     then styled.mode(:strikethrough)
             when "gray"       then styled.fore(:dark_gray)
             when "red"        then styled.fore(:red)
             when "green"      then styled.fore(:green)
             when "yellow"     then styled.fore(:yellow)
             when "magenta"    then styled.fore(:magenta)
             when "cyan"       then styled.fore(:cyan)
             when "light-blue" then styled.fore(:light_blue)
             else                   raise "Unknown style '#{name}'"
             end
  end

  shown = styled.toggle(true).to_s
  return shown unless linked

  file = (base / text.match!(LOCATION)[1]).expand
  # A URL's path: `/` between parts, and one before a Windows drive.
  drive = file.drive
  path = drive ? "/#{drive}#{URI.encode_path(file.to_posix.to_s.lchop(drive.to_s))}" : URI.encode_path(file.to_s)

  "\e]8;;file://#{System.hostname}#{path}\e\\#{shown}\e]8;;\e\\"
end
