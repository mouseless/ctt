require "file_utils"
require "../src/ctt_cli"

module UnionBench
  extend self

  SIZES = {10_000, 20_000}
  DEPTH = 5
  RUNS  = 5

  SCHEMA = <<-CTTS
    @source schema {
      lists: list*;

      list {
        id: string;
        codes: string?;
        names: string*;
        items: item*;
        eithers: string | item*;
        keyed: string | item*;
        written: string | item*;
      }

      item {
        id: string?;
        note: string?;
        copied: mark | string?;
        flag: mark | string?;
        flags: mark | string*;
        kids: kid*;
      }

      kid { id: string; kids: kid*; }
    }

    @target schema {
      outers: outer*;

      outer { eithers: string | inner*; }
      inner { id: string?; }
    }
    CTTS

  VALUES_MAP = "@map {\n  :root { outers: select(list#long); }\n  outer { eithers: select(::names); }\n}\n"
  MIXED_MAP  = "@map {\n  :root { outers: select(list#mixed); }\n  outer { eithers: select(::eithers); }\n}\n"

  RULES = {
    {"attach %{size} values, auto implied", VALUES_MAP},
    {"attach %{size} values, a text given", "#{VALUES_MAP}\n@target { outer { eithers: \"text\"; } }\n"},
    {"attach %{size} values, a node built", "#{VALUES_MAP}\n@target { outer { eithers: inner; } }\n"},
    {"select a mixed list of %{size}, its nodes #{DEPTH} deep", MIXED_MAP},
    {"key %{size} nodes by a call", "@source { list#long { keyed: split(attr(codes), \".\") item; } }\n"},
    {"a position among %{size} items", "@source { list#long > item:nth-child(%{middle}) { note: \"x\"; } }\n"},
    {"a mark | string call on %{size} nodes", "@source { list#long > item { flag: attr(copied); } }\n"},
    {"a mark | string call on %{size} nodes, listed",
     "@source { list#long > item { flags: true, \"word\", attr(copied); } }\n"},
  }

  def kids(json : JSON::Builder, depth : Int32) : Nil
    return if depth.zero?

    json.field("kids") do
      json.array do
        json.object do
          json.field("id", "Kid")
          kids(json, depth - 1)
        end
      end
    end
  end

  def long(json : JSON::Builder, size : Int32) : Nil
    json.object do
      json.field("id", "Long")
      json.field("codes", (0...size).join(".") { |item| "key#{item}" })
      json.field("names") { json.array { size.times { |item| json.string("Name#{item}") } } }
      json.field("items") do
        json.array do
          size.times do |item|
            json.object do
              json.field("id", "Item#{item}")
              item.even? ? json.field("copied", true) : json.field("copied", "word")
            end
          end
        end
      end
    end
  end

  def mixed(json : JSON::Builder, size : Int32) : Nil
    json.object do
      json.field("id", "Mixed")
      json.field("eithers") do
        json.array do
          (size // 2).times do |item|
            json.string("Text#{item}")
            json.object do
              json.field("$type", "Item")
              json.field("id", "Deep#{item}")
              kids(json, DEPTH)
            end
          end
        end
      end
    end
  end

  def tree_json(size : Int32) : String
    JSON.build do |json|
      json.object do
        json.field("lists") do
          json.array do
            long(json, size)
            mixed(json, size)
          end
        end
      end
    end
  end

  def sheet(rules : String) : String
    "#{SCHEMA}\n\n@import source tree \"./source.json\";\n\n#{rules}"
  end

  def measure(label : String, & : -> Time::Span) : Nil
    elapsed = Time::Span.zero
    RUNS.times { elapsed += yield }
    printf "%-52s %10.2f ms per run\n", label, (elapsed / RUNS).total_milliseconds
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
        File.write(folder / "main.ctts", sheet(rules % {size: size, middle: size // 2}))
        project = Ctt::Project.new((folder / "main.ctts").to_s)
        measure(label % {size: size}) do
          prepared = project.prepare(folder.to_s)

          timed { project.run(prepared) }
        end
      end

      texts = (0...size).join(", ") { |item| "\"text#{item}\"" }
      File.write(folder / "main.ctts", sheet("@source { list#long { written: #{texts}; } }\n"))
      project = Ctt::Project.new((folder / "main.ctts").to_s)
      question = Ctt::Diagnostics::Question.new(Ctt::Transforming::Result::RULE_KIND_SOURCE, "list#long::written")
      text = Ctt::Output::AnswerText.new
      traced = [] of Ctt::Transforming::Result
      measure("write #{size} texts to a split list, traced") do
        prepared = project.prepare(folder.to_s)

        timed { traced << project.run(prepared, traced: true) }
      end
      measure("inspect source 'list#long::written' on #{size}") do
        timed { text.render(traced.last.inspect(question)) }
      end
    end
  end
end
