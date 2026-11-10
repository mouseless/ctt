require "../src/bake"

def sheet(rules : Int32) : String
  String.build do |io|
    io << "define annotation {\n  entity { target: type; }\n  dangerous { target: method; }\n}\n\nannotations {\n"
    rules.times do |index|
      io << "  /* rule #{index} */\n  :type.entity :method#delete-#{index} { add: dangerous; }\n"
    end

    io << "}\n"
  end
end

[100, 1_000, 10_000, 100_000].each do |rules|
  source = sheet(rules)
  Bake::Parsing::Parser.parse(source, "warm.bake")
  runs = 20
  started = Time.instant
  runs.times { Bake::Parsing::Parser.parse(source, "bench.bake") }
  elapsed = (Time.instant - started) / runs
  printf "%7d rules  %8d lines  %6.0f KB  %8.2f ms per parse\n",
    rules, source.count('\n'), source.bytesize / 1024.0, elapsed.total_milliseconds
end
