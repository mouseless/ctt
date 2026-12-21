require "file_utils"
require "../src/ctt_cli"

module InspectBench
  extend self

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

  def measure(label : String, & : -> String) : Nil
    GC.collect
    started = Time.instant
    lines = yield.count('\n') + 1
    printf "%-50s %9.2f ms  %7d lines\n", label, (Time.instant - started).total_milliseconds, lines
  end

  def question(
    selector : String,
    misses = false,
  ) : Ctt::Diagnostics::Question
    Ctt::Diagnostics::Question.new(Ctt::Transforming::Result::RULE_KIND_SOURCE, selector, misses: misses)
  end

  def run : Nil
    folder = Path[File.tempname("cttt-bench")]
    at_exit { FileUtils.rm_rf(folder.to_s) }
    Dir.mkdir_p(folder)
    File.write(folder / "schema.json", SCHEMA_JSON)
    File.write(folder / "source.json", tree_json)
    File.write(folder / "main.ctts", String.build do |io|
      io << %(@import source {\n  schema: "./schema.json";\n  tree: "./source.json";\n}\n\n)
      io << "@source schema {\n  type { entity: mark?; }\n  method { dangerous: mark?; }\n}\n\n@source {\n"
      RULES.times do |index|
        io << "  type.entity#type#{index % TYPES} method#method#{index % 10} !optional { dangerous: auto; }\n"
      end
      io << "}\n"
    end)

    project = Ctt::Project.new((folder / "main.ctts").to_s)
    prepared = project.prepare(folder.to_s)
    result = project.run(prepared, traced: true)
    text = Ctt::Output::AnswerText.new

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
  end
end
