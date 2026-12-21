require "file_utils"
require "../src/ctt_cli"

module RelationBench
  extend self

  SIZES = {2_000, 4_000}
  RUNS  = 5

  SCHEMA = <<-CTTS
    @source schema {
      items: item*;

      item {
        id: string;
        pal: ref(item)?;
        star: rel(item, starred)?;
      }
    }
    CTTS

  RULES = {
    {"take a role back from a node %{size} refs reach", "@source { item { star: none; } }\n"},
  }

  def tree_json(size : Int32) : String
    JSON.build do |json|
      json.object do
        json.field("items") do
          json.array do
            json.object { json.field("id", "Hub") }
            size.times do |item|
              json.object do
                json.field("id", "Item#{item}")
                json.field("pal", "Hub")
                json.field("star", "Hub")
              end
            end
          end
        end
      end
    end
  end

  def timed(& : -> _) : Time::Span
    GC.collect
    started = Time.instant
    yield

    Time.instant - started
  end

  def run : Nil
    SIZES.each do |size|
      folder = Path[File.tempname("cttt-bench")]
      at_exit { FileUtils.rm_rf(folder.to_s) }
      Dir.mkdir_p(folder)
      File.write(folder / "source.json", tree_json(size))

      RULES.each do |(label, rules)|
        File.write(folder / "main.ctts", "#{SCHEMA}\n\n@import source tree \"./source.json\";\n\n#{rules}")
        project = Ctt::Project.new((folder / "main.ctts").to_s)
        elapsed = Time::Span.zero
        RUNS.times do
          prepared = project.prepare(folder.to_s)
          elapsed += timed { project.run(prepared) }
        end

        printf "%-52s %10.2f ms per run\n", label % {size: size}, (elapsed / RUNS).total_milliseconds
      end
    end
  end
end
