require "./target_pages"

module TargetBench
  extend self

  def run : Nil
    [250, 2_500].each do |types|
      TARGET_SHAPES.each do |shape, (target_rules, values)|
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
          types, types * (1 + COMPONENTS + values), shape, (elapsed / runs).total_milliseconds
      end
    end
  end
end
