require "file_utils"
require "../src/ctt_cli"

module TreeBench
  extend self

  RUNS = 5

  SCHEMA_JSON = <<-JSON
    {
      "required": ["parents"],
      "properties": { "parents": { "type": "array", "items": { "$ref": "#/$defs/Parent" }, "default": [] } },
      "$defs": {
        "Parent": {
          "required": ["id", "children"],
          "properties": {
            "id": { "type": "string" },
            "flag": { "type": "boolean" },
            "children": { "type": "array", "items": { "$ref": "#/$defs/Child" }, "default": [] }
          }
        },
        "Child": { "required": ["id"], "properties": { "id": { "type": "string" } } }
      }
    }
    JSON

  def tree_json(nodes : Int32) : String
    JSON.build(2) do |json|
      json.object do
        json.field("parents") do
          json.array do
            (nodes // 10).times do |parent|
              json.object do
                json.field("id", "Parent#{parent}")
                json.field("flag", parent.even?)
                json.field("children") do
                  json.array { 9.times { |child| json.object { json.field("id", "Child#{child}") } } }
                end
              end
            end
          end
        end
      end
    end
  end

  def timed(folder : Path) : {Time::Span, Time::Span}
    project = Ctt::Project.new((folder / "main.ctts").to_s)
    project.prepare(folder.to_s)
    parse = prepare = Time::Span.zero
    RUNS.times do
      GC.collect
      project.prepare(folder.to_s)
      parse += project.timings[Ctt::Project::STAGE_PARSE]
      prepare += project.timings[Ctt::Project::STAGE_PREPARE]
    end

    {parse / RUNS, prepare / RUNS}
  end

  def report(nodes : Int32, kind : String, bytes : Int32, times : {Time::Span, Time::Span}) : Nil
    parse, prepare = times
    printf "%7d nodes  %-5s  %6.0f KB  parse %8.2f ms  prepare %8.2f ms  total %8.2f ms\n",
      nodes, kind, bytes / 1024.0, parse.total_milliseconds, prepare.total_milliseconds,
      (parse + prepare).total_milliseconds
  end

  def run : Nil
    [1_000, 10_000, 100_000].each do |nodes|
      folder = Path[File.tempname("cttt-bench")]
      at_exit { FileUtils.rm_rf(folder.to_s) }
      Dir.mkdir_p(folder)
      File.write(folder / "schema.json", SCHEMA_JSON)
      json = tree_json(nodes)

      File.write(folder / "source.json", json)
      File.write(folder / "main.ctts", %(@import source {\n  schema: "./schema.json";\n  tree: "./source.json";\n}\n))
      report(nodes, "json", json.bytesize, timed(folder))

      File.delete(folder / "source.json")
      sheet = %(@import source schema "./schema.json";\n\n@source tree #{json}\n)
      File.write(folder / "main.ctts", sheet)
      report(nodes, "ctts", sheet.bytesize, timed(folder))
    end
  end
end
