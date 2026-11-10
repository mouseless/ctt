require "../src/bake"

# inspect, with and without misses, on the run benchmark's largest case: 11,000 nodes,
# 10,000 rules, every rule giving the same mark.
TYPES =  1_000
RULES = 10_000

SCHEMA_JSON = <<-JSON
  {
    "required": ["types"],
    "properties": { "types": { "type": "array", "items": { "$ref": "#/$defs/Type" }, "default": [] } },
    "$defs": {
      "Type": {
        "required": ["id", "methods"],
        "properties": {
          "id": { "type": "string" },
          "methods": { "type": "array", "items": { "$ref": "#/$defs/Method" }, "default": [] }
        }
      },
      "Method": { "required": ["id"], "properties": { "id": { "type": "string" } } }
    }
  }
  JSON

def tree_json : String
  JSON.build do |json|
    json.object do
      json.field("types") do
        json.array do
          TYPES.times do |type|
            json.object do
              json.field("id", "Type#{type}")
              json.field("entity", true) if type.even?
              json.field("methods") do
                json.array { 10.times { |method| json.object { json.field("id", "Method#{method}") } } }
              end
            end
          end
        end
      end
    end
  end
end

folder = Path[File.tempname("bake-bench")]
Dir.mkdir_p(folder)
File.write(folder / "schema.json", SCHEMA_JSON)
File.write(folder / "source.json", tree_json)
File.write(folder / "main.bake", String.build do |io|
  io << %(@import source {\n  schema: "./schema.json";\n  tree: "./source.json";\n}\n\n)
  io << "@source schema {\n  type { entity: mark?; }\n  method { dangerous: mark?; }\n}\n\n@source {\n"
  RULES.times { |index| io << "  type.entity#type#{index % TYPES} method#method#{index % 10} { dangerous: auto; }\n" }
  io << "}\n"
end)

def measure(label : String, & : -> String) : Nil
  started = Time.instant
  lines = yield.count('\n') + 1
  printf "%-50s %9.2f ms  %7d lines\n", label, (Time.instant - started).total_milliseconds, lines
end

project = Bake::Project.new((folder / "main.bake").to_s)
prepared = project.prepare(folder.to_s)
result = project.run(prepared, traced: true)
text = Bake::Output::AnswerText.new

def question(selector : String, misses = false) : Bake::Output::Question
  Bake::Output::Question.new(Bake::Baking::Result::SOURCE, selector, misses: misses)
end

{
  {"type#type4 method#method4", false},
  {"method", false},
  {"type#type1 method#method1::dangerous", true},
  {"type#type3::dangerous", true},
  {"type#type1", true},
}.each do |selector, misses|
  label = "inspect source '#{selector}'#{" --misses" if misses}"
  measure(label) { text.render(result.inspect(question(selector, misses))) }
end
