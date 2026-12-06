require "file_utils"
require "../src/ctt_cli"

TARGET_SOURCE_SCHEMA = <<-JSON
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

TARGET_SCHEMA_BLOCK = <<-CTTS
  @target schema {
    pages: page*;
    page { title: string?; actions: button*; }
    button { label: string?; }
  }
  CTTS

TARGET_MAP = <<-CTTS
  @map {
    :root { pages: select(type); }
    page { actions: select(> method); }
  }
  CTTS

TARGET_VALUES = <<-CTTS
  @target schema { page { names: string*; } }
  @map { page { names: select(> method::id); } }
  @target { page::names { content: content(); } }
  CTTS

# each shape's target rules and how many attachments a type gets
TARGET_SHAPES = {
  "auto implied"    => {"", 11},
  "auto written"    => {"@target {\n  :root { pages: auto; }\n  page { actions: auto; }\n}\n", 11},
  "values given"    => {"@target {\n  page { title: \"Page\"; }\n  button { label: \"Button\"; }\n}\n", 11},
  "nodes built"     => {"@target { page::actions { content: button { label: \"Button\"; }; } }\n", 11},
  "nodes filtered"  => {"@target { page::actions(#method0) { content: button { label: \"First\"; }; } }\n", 11},
  "values attached" => {TARGET_VALUES, 21},
}

def target_tree_json(types : Int32) : String
  JSON.build do |json|
    json.object do
      json.field("types") do
        json.array do
          types.times do |type|
            json.object do
              json.field("id", "Type#{type}")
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

def target_sheet(target_rules : String) : String
  String.build do |io|
    io << %(@import source { schema: "./schema.json"; tree: "./tree.json"; }\n\n)
    io << TARGET_SCHEMA_BLOCK << "\n\n" << TARGET_MAP << "\n\n" << target_rules
  end
end

[1_000, 10_000].each do |types|
  TARGET_SHAPES.each do |shape, (target_rules, attached)|
    folder = Path[File.tempname("cttt-bench")]
    at_exit { FileUtils.rm_rf(folder.to_s) }
    Dir.mkdir_p(folder)
    File.write(folder / "schema.json", TARGET_SOURCE_SCHEMA)
    File.write(folder / "tree.json", target_tree_json(types))
    File.write(folder / "main.ctts", target_sheet(target_rules))
    project = Ctt::Project.new((folder / "main.ctts").to_s)
    runs = 5
    elapsed = Time::Span.zero
    runs.times do
      prepared = project.prepare(folder.to_s)
      GC.collect
      started = Time.instant
      prepared.program.run(prepared)
      elapsed += Time.instant - started
    end

    printf "%6d types  %6d attached  %-15s  %9.2f ms per run\n",
      types, types * attached, shape, (elapsed / runs).total_milliseconds
  end
end
