require "file_utils"
require "../src/ctt_cli"

module ListBench
  extend self

  ITEMS = 20_000

  SCHEMA_JSON = <<-JSON
    {
      "required": ["lists"],
      "properties": { "lists": { "type": "array", "items": { "$ref": "#/$defs/List" }, "default": [] } },
      "$defs": {
        "List": {
          "required": ["id", "items"],
          "properties": {
            "id": { "type": "string" },
            "items": { "type": "array", "items": { "$ref": "#/$defs/Item" }, "default": [] }
          }
        },
        "Item": { "properties": { "id": { "type": "string" }, "flag": { "type": "boolean" } } }
      }
    }
    JSON

  def tree_json(given : Bool) : String
    JSON.build do |json|
      json.object do
        json.field("lists") do
          json.array do
            json.object do
              json.field("id", "Long")
              json.field("items") do
                json.array { ITEMS.times { |item| json.object { json.field("id", "Item#{item}") if given } } }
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

  def question(selector : String) : Ctt::Diagnostics::Question
    Ctt::Diagnostics::Question.new(Ctt::Transforming::Result::RULE_KIND_SOURCE, selector)
  end

  def run : Nil
    {true, false}.each do |given|
      kind = given ? "given IDs" : "generated IDs"
      folder = Path[File.tempname("cttt-bench")]
      at_exit { FileUtils.rm_rf(folder.to_s) }
      Dir.mkdir_p(folder)
      File.write(folder / "schema.json", SCHEMA_JSON)
      File.write(folder / "source.json", tree_json(given))
      File.write(folder / "main.ctts", %(@import source {\n  schema: "./schema.json";\n  tree: "./source.json";\n}\n))

      project = Ctt::Project.new((folder / "main.ctts").to_s)
      prepared = nil
      measure("#{ITEMS} items, #{kind}: load") { prepared = project.prepare(folder.to_s) }
      tree = prepared.not_nil!.source.not_nil!
      last = tree.nodes.last
      prefix = given ? "item#item#{ITEMS - 1}" : "item##{last.id.text[0, 7]}"

      {"item", prefix}.each do |selector|
        File.write(
          folder / "main.ctts",
          "@import source {\n  schema: \"./schema.json\";\n  tree: \"./source.json\";\n}\n\n" \
          "@source {\n  #{selector} { flag: true; }\n}\n",
        )
        rule = Ctt::Project.new((folder / "main.ctts").to_s)
        ready = rule.prepare(folder.to_s)
        measure("#{ITEMS} items, #{kind}: run '#{selector}'") { rule.run(ready) }
      end

      traced = project.run(project.prepare(folder.to_s), traced: true)
      text = Ctt::Output::AnswerText.new
      measure("#{ITEMS} items, #{kind}: inspect source 'item'") { text.render(traced.inspect(question("item"))) }
    end
  end
end
