require "../src/ctt_cli"
require "./parse_bench"
require "./run_bench"
require "./inspect_bench"
require "./list_bench"
require "./function_bench"
require "./change_bench"
require "./target_bench"
require "./tree_bench"
require "./union_bench"
require "./relation_bench"
require "./coverage_bench"

BENCHES = {
  "parse"    => ->ParseBench.run,
  "run"      => ->RunBench.run,
  "inspect"  => ->InspectBench.run,
  "list"     => ->ListBench.run,
  "function" => ->FunctionBench.run,
  "change"   => ->ChangeBench.run,
  "target"   => ->TargetBench.run,
  "tree"     => ->TreeBench.run,
  "union"    => ->UnionBench.run,
  "relation" => ->RelationBench.run,
  "coverage" => ->CoverageBench.run,
}

(ARGV.empty? ? BENCHES.keys : ARGV).each do |name|
  bench = BENCHES[name]? || abort("no bench #{name}: #{BENCHES.keys.join(", ")}")
  GC.collect
  bench.call
end
