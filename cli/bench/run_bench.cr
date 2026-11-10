require "../src/bake"

# A tree of `types` types with 10 methods each, and `rules` rules adding an
# annotation to one method of one type each, the shape real conventions have.
def tree_json(types : Int32) : String
  JSON.build do |json|
    json.object do
      json.field("types") do
        json.array do
          types.times do |type|
            json.object do
              json.field("name", "Type#{type}")
              json.field("$annotations") { json.object { json.field("entity", true) } } if type.even?
              json.field("methods") do
                json.array { 10.times { |method| json.object { json.field("name", "Method#{method}") } } }
              end
            end
          end
        end
      end
    end
  end
end

SCHEMA = File.expand_path("#{__DIR__}/../../specs/source.schema.json")

def sheet(rules : Int32, types : Int32) : String
  String.build do |io|
    io << %(define metamodel { src: "#{SCHEMA}"; }\n\n)
    io << "define annotation {\n  entity { target: type; }\n  dangerous { target: method; }\n}\n\nannotations {\n"
    rules.times do |index|
      io << "  type.entity#type#{index % types} method#method#{index % 10} { add: dangerous; }\n"
    end
    io << "}\n"
  end
end

schema = Bake::Domain::Schema.from_json(JSON.parse(File.read(SCHEMA)), SCHEMA)
[{100, 100}, {1_000, 1_000}, {1_000, 10_000}].each do |types, rules|
  folder = Path[File.tempname("bake-bench")]
  Dir.mkdir_p(folder)
  File.write(folder / "main.bake", sheet(rules, types))
  program = Bake::Project.new((folder / "main.bake").to_s).prepare(folder.to_s).program
  runs = 5
  elapsed = Time::Span.zero
  runs.times do
    tree = Bake::Domain::Tree.from_json(JSON.parse(tree_json(types)), schema)
    started = Time.instant
    program.run(tree)
    elapsed += Time.instant - started
  end
  printf "%6d types  %6d members  %6d rules  %9.2f ms per run\n",
    types, types * 11, rules, (elapsed / runs).total_milliseconds
end
