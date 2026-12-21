require "../src/ctt_cli"

module ParseBench
  extend self

  def sheet(rules : Int32) : String
    String.build do |io|
      io << "@source {\n"
      rules.times do |index|
        io << "  /* rule #{index} */\n  type.entity method#delete#{index} { dangerous: auto; }\n"
      end

      io << "}\n"
    end
  end

  def run : Nil
    [100, 1_000, 10_000, 100_000].each do |rules|
      source = sheet(rules)
      Ctt::Parsing::Parser.new(source, "warm.ctts").parse
      runs = 20
      GC.collect
      started = Time.instant
      runs.times { Ctt::Parsing::Parser.new(source, "bench.ctts").parse }
      elapsed = (Time.instant - started) / runs
      printf "%7d rules  %8d lines  %6.0f KB  %8.2f ms per parse\n",
        rules, source.count('\n'), source.bytesize / 1024.0, elapsed.total_milliseconds
    end
  end
end
