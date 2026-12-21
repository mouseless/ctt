require "file_utils"
require "../src/ctt_cli"

module FunctionBench
  extend self

  SIZES = {10_000, 20_000}

  SCHEMA_JSON = <<-JSON
    {
      "required": ["lists"],
      "properties": { "lists": { "type": "array", "items": { "$ref": "#/$defs/List" }, "default": [] } },
      "$defs": {
        "List": {
          "required": ["id", "items"],
          "properties": {
            "id": { "type": "string" },
            "names": { "type": "array", "items": { "type": "string" }, "default": [] },
            "items": { "type": "array", "items": { "$ref": "#/$defs/Item" }, "default": [] }
          }
        },
        "Item": { "required": ["id"], "properties": { "id": { "type": "string" } } }
      }
    }
    JSON

  SHEET_SCHEMA = <<-CTTS
    @source schema {
      list {
        joined: string?;
        one-name: string?;
        one: ref(item)?;
        picked: ref(item)*;
      }
    }
    CTTS

  RULES = {
    {"concat()", "list { names: concat(attr(names), \"-x\"); }"},
    {"join()", "list { joined: join(attr(names), \",\"); }"},
    {"nth(), values", "list { one-name: nth(attr(names), %{middle}); }"},
    {"nth(), nodes", "list { one: nth(select(> item), %{middle}); }"},
    {"distinct(), values", "list { names: distinct(attr(names)); }"},
    {"distinct(), nodes", "list { picked: distinct(select(> item)); }"},
    {"without(), values", "list { names: without(attr(names), \"Name1\"); }"},
    {"without(), nodes", "list { picked: without(select(> item), first(select(> item))); }"},
    {"with(), values", "list { names: with(attr(names), after(\"Name1\"), \"new\"); }"},
    {"insert(), values", "list { names: insert(after(\"Name1\"), \"new\"); }"},
    {"move(), values", "list { names: move(\"Name1\", last); }"},
    {"move(), nodes", "list { items: move(#item1, last); }"},
    {"to-sorted(), values", "list { names: to-sorted(attr(names), item()); }"},
    {"to-sorted(), nodes", "list { picked: to-sorted(select(> item), attr(id of item())); }"},
    {"sort(), values", "list { names: sort(item()); }"},
    {"sort(), nodes", "list { items: sort(attr(id of item())); }"},
  }

  def tree_json(size : Int32) : String
    JSON.build do |json|
      json.object do
        json.field("lists") do
          json.array do
            json.object do
              json.field("id", "Long")
              json.field("names") do
                json.array { size.times { |item| json.string("Name#{(size - item) % (size // 2)}") } }
              end
              json.field("items") do
                json.array { size.times { |item| json.object { json.field("id", "Item#{size - item}") } } }
              end
            end
          end
        end
      end
    end
  end

  def measure(label : String, & : -> _) : Nil
    GC.collect
    started = Time.instant
    yield
    printf "%-52s %10.2f ms\n", label, (Time.instant - started).total_milliseconds
  end

  def run : Nil
    SIZES.each do |size|
      folder = Path[File.tempname("cttt-bench")]
      at_exit { FileUtils.rm_rf(folder.to_s) }
      Dir.mkdir_p(folder)
      File.write(folder / "schema.json", SCHEMA_JSON)
      File.write(folder / "source.json", tree_json(size))

      RULES.each do |(label, rule)|
        File.write(
          folder / "main.ctts",
          "@import source {\n  schema: \"./schema.json\";\n  tree: \"./source.json\";\n}\n\n" \
          "#{SHEET_SCHEMA}\n\n@source {\n  #{rule % {middle: size // 2}}\n}\n",
        )
        project = Ctt::Project.new((folder / "main.ctts").to_s)
        prepared = project.prepare(folder.to_s)
        measure("#{size} items: #{label}") { project.run(prepared) }
      end
    end
  end
end
