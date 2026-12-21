require "file_utils"
require "../src/ctt_cli"

module ChangeBench
  extend self

  ITEMS   = 20_000
  RULES   = 10_000
  SIBLING =  2_000

  SCHEMA = <<-CTTS
    @source schema {
      types: type*;
      lists: list*;

      type { id: string; entity: mark?; methods: method*; }
      method { id: string; dangerous: mark?; }
      list { id: string; items: item*; }
      item { id: string?; kids: kid*; buddy: ref(item)?; pal: ref(item)?; crossing: mark?; }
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
                json.field("methods") do
                  json.array { 10.times { |method| json.object { json.field("id", "Method#{method}") } } }
                end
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

            json.object do
              json.field("id", "Named")
              json.field("items") do
                json.array do
                  SIBLING.times do |item|
                    json.object do
                      json.field("id", "Item#{item}")
                      json.field("pal", "Named/Item#{(item + 1) % SIBLING}")
                      json.field("kids") do
                        json.array { 5.times { |kid| json.object { json.field("id", "Kid#{kid}") } } }
                      end
                    end
                  end
                end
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
    printf "%-62s %10.2f ms\n", label, (Time.instant - started).total_milliseconds
  end

  SIBLING_RULE = "  list#named { > item { buddy: first(select(& > item#item0)); } }\n"
  ROOT_RULE    = "  list#named { > item { buddy: first(select(:root item#item0)); } }\n"
  CROSS_RULE   = "  list#named > item:has(::pal -> item) { crossing: auto; }\n"
  TO_ID_RULE   = "  list#named > item { buddy: first(select(:root item::pal -> #item0)); }\n"

  def run : Nil
    folder = Path[File.tempname("cttt-bench")]
    at_exit { FileUtils.rm_rf(folder.to_s) }
    Dir.mkdir_p(folder)
    File.write(folder / "source.json", tree_json)

    reads = String.build do |io|
      RULES.times do |index|
        io << "  type#type#{index % 1_000}.entity method#method#{index % 10} !optional { dangerous: auto; }\n"
      end
    end

    {
      "compile #{RULES} rules reading an unwritten attribute" => reads,
      "clear a list of #{ITEMS} items"                        => "  list#long { items: empty; }\n",
      "build a keyed child on #{ITEMS} items without an ID"   => "  item { kids: \"first\" {}; }\n",
      "select a sibling by & on #{SIBLING} items"             => SIBLING_RULE,
      "select from :root on #{SIBLING} items"                 => ROOT_RULE,
      "cross a ref in :has() on #{SIBLING} items"             => CROSS_RULE,
      "select across a ref to an ID on #{SIBLING} items"      => TO_ID_RULE,
    }.each do |label, rules|
      File.write(folder / "main.ctts", "#{SCHEMA}\n\n@import source tree \"./source.json\";\n\n@source {\n#{rules}}\n")
      project = Ctt::Project.new((folder / "main.ctts").to_s)
      prepared = nil
      measure("#{label}: prepare") { prepared = project.prepare(folder.to_s) }
      measure("#{label}: run") { project.run(prepared.not_nil!) }
    end
  end
end
