require "./bake"

USAGE = "Usage: bake <sheet.bake> [model.json]"

unless ARGV.size.in?(1..2)
  STDERR.puts USAGE
  exit 1
end

sheet = File.read(ARGV[0])
model = JSON.parse(ARGV[1]? ? File.read(ARGV[1]) : "{}")

begin
  puts Bake.bake(sheet, model).to_pretty_json
rescue error : Bake::SheetError
  STDERR.puts error.message
  exit 1
end
