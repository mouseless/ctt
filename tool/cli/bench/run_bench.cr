require "file_utils"
require "../src/ctt_cli"

module RunBench
  extend self

  EMPTY_TARGET = Ctt::Trees::Tree.empty(
    Ctt::Trees::TreeName::Target.new,
    Ctt::Schemas::Schema.empty(Ctt::Config::Settings::DEFAULT_TARGET_ID),
  )

  record SourceOnly, source : Ctt::Trees::Tree, target = EMPTY_TARGET do
    include Ctt::Trees::TreePair
  end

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

  def tree_json(types : Int32) : String
    JSON.build do |json|
      json.object do
        json.field("types") do
          json.array do
            types.times do |type|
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

  def sheet(rules : Int32, types : Int32) : String
    String.build do |io|
      io << %(@import source schema "./schema.json";\n\n)
      io << "@source schema {\n  type { entity: mark?; }\n  method { dangerous: mark?; }\n}\n\n@source {\n"
      rules.times do |index|
        io << "  type.entity#type#{index % types} method#method#{index % 10} !optional { dangerous: auto; }\n"
      end

      io << "}\n"
    end
  end

  def run : Nil
    [{100, 100}, {1_000, 1_000}, {1_000, 10_000}].each do |types, rules|
      folder = Path[File.tempname("cttt-bench")]
      at_exit { FileUtils.rm_rf(folder.to_s) }
      Dir.mkdir_p(folder)
      File.write(folder / "schema.json", SCHEMA_JSON)
      File.write(folder / "main.ctts", sheet(rules, types))
      project = Ctt::Project.new((folder / "main.ctts").to_s)
      program = project.prepare(folder.to_s, with_tree: false).program
      schema = Ctt::Schemas::Schema.empty(Ctt::Config::Settings::DEFAULT_SOURCE_ID)
      reader = Ctt::Imports::JsonSchema::BlockReader.new(
        JSON.parse(SCHEMA_JSON), Ctt::Imports::JsonText.new("schema.json", SCHEMA_JSON)
      )
      errors = [] of Ctt::Error
      declaring = Ctt::Schemas::SchemaBlocks.new(schema, errors, Ctt::Trees::TreeName::Source.new)
      declaring.declare([reader.as(Ctt::Imports::SchemaReader)])
      raise errors.first unless errors.empty?
      runs = 5
      elapsed = Time::Span.zero
      runs.times do
        content = JSON.parse(tree_json(types)).to_value
        tree = Ctt::Imports::TreeReader.new(schema, Ctt::Trees::TreeName::Source.new).tree(content) { }
        GC.collect
        started = Time.instant
        program.run(SourceOnly.new(tree))
        elapsed += Time.instant - started
      end

      printf "%6d types  %6d nodes  %6d rules  %9.2f ms per run\n",
        types, types * 11, rules, (elapsed / runs).total_milliseconds
    end
  end
end
