require "option_parser"
require "./bake"

USAGE_ERROR = 2
DEFAULT_OUT = ".baked"

rules = [] of String
model_path = nil.as(String?)
out_dir = DEFAULT_OUT
emit = Set(String).new

def fail_usage(message : String, parser : OptionParser) : NoReturn
  STDERR.puts message
  STDERR.puts parser
  exit USAGE_ERROR
end

parser = OptionParser.new do |options|
  options.banner = "Usage: bake <rules>... --model <model.json> [--out <dir>] [--emit #{Bake::OPT_IN_FILES.keys.join(",")}]"
  options.on("--model PATH", "The domain model, as JSON") { |path| model_path = path }
  options.on("--out DIR", "Write emitted files here (default: #{DEFAULT_OUT})") { |dir| out_dir = dir }
  options.on("--emit LIST", "Also emit, comma-separated: #{Bake::OPT_IN_FILES.keys.join(", ")}") do |list|
    emit.concat(list.split(','))
  end
  options.on("-h", "--help", "Show this help") do
    puts options
    exit
  end
  options.unknown_args { |before_dash, after_dash| rules.concat(before_dash + after_dash) }
end

parser.invalid_option { |option| fail_usage("Unknown option: #{option}", parser) }
parser.missing_option { |option| fail_usage("Missing value for #{option}", parser) }
parser.parse

unknown_emit = emit - Bake::OPT_IN_FILES.keys.to_set
fail_usage("Unknown --emit value: #{unknown_emit.join(", ")}", parser) unless unknown_emit.empty?
fail_usage("No rules given", parser) if rules.empty?
model_file = model_path
fail_usage("--model is required", parser) unless model_file

begin
  sheets = Bake::SheetFiles.read(rules)
  files = Bake.bake(sheets, JSON.parse(File.read(model_file)), emit)
rescue error : ArgumentError | File::NotFoundError
  fail_usage(error.message || error.class.name, parser)
rescue error : Bake::SheetError
  STDERR.puts error.message
  exit 1
end

files.each do |name, content|
  path = File.join(out_dir, name)
  Dir.mkdir_p(File.dirname(path))
  File.write(path, content.to_pretty_json + "\n")
end
