require "file_utils"
require "../src/ctt"

# What the other benches leave out: compiling many rules, which they run
# outside their timers, and rules that change a dump-sized tree's shape,
# taking nodes out and building keyed ones.
ITEMS = 20_000
RULES = 10_000

SCHEMA = <<-CTTS
  @source schema {
    types: type*;
    lists: list*;

    type { id: string; entity: mark?; methods: method*; }
    method { id: string; dangerous: mark?; }
    list { id: string; items: item*; }
    item { id: string?; kids: kid*; }
    kid { id: string; }
  }
  CTTS

def tree_json : String
  JSON.build do |json|
    json.object do
      json.field("types") do
        json.array do
          1_000.times do |type|
            json.object do
              json.field("id", "Type#{type}")
              json.field("methods") { json.array { 10.times { |method| json.object { json.field("id", "Method#{method}") } } } }
            end
          end
        end
      end

      json.field("lists") do
        json.array do
          json.object do
            json.field("id", "Long")
            json.field("items") { json.array { ITEMS.times { json.object { } } } }
          end
        end
      end
    end
  end
end

def measure(label : String, & : -> _) : Nil
  started = Time.instant
  yield
  printf "%-62s %10.2f ms\n", label, (Time.instant - started).total_milliseconds
end

folder = Path[File.tempname("cttt-bench")]
at_exit { FileUtils.rm_rf(folder.to_s) }
Dir.mkdir_p(folder)
File.write(folder / "source.json", tree_json)

# `.entity` is read by every rule and written by none: the order check's
# worst case, a full search per read.
reads = String.build do |io|
  RULES.times { |index| io << "  type#type#{index % 1_000}.entity method#method#{index % 10} { dangerous: auto; }\n" }
end

{
  "compile #{RULES} rules reading an unwritten attribute" => reads,
  "clear a list of #{ITEMS} items"                        => "  list#long { items: empty; }\n",
  "build a keyed child on #{ITEMS} items without an ID"   => "  item { kids: \"first\" {}; }\n",
}.each do |label, rules|
  File.write(folder / "main.ctts", "#{SCHEMA}\n\n@import source tree \"./source.json\";\n\n@source {\n#{rules}}\n")
  project = Ctt::Project.new((folder / "main.ctts").to_s)
  prepared = nil
  measure("#{label}: prepare") { prepared = project.prepare(folder.to_s) }
  measure("#{label}: run") { project.run(prepared.not_nil!) }
end
