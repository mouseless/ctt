require "./target_pages"

WRITE_EXPORT = %(@export target tree "target.json";)

[250, 2_500].each do |types|
  folder = Path[File.tempname("cttt-bench")]
  at_exit { FileUtils.rm_rf(folder.to_s) }
  Dir.mkdir_p(folder)
  File.write(folder / "schema.json", TARGET_SOURCE_SCHEMA)
  File.write(folder / "tree.json", target_tree_json(types))
  File.write(folder / "main.ctts", "#{target_sheet(TARGET_GIVEN)}\n\n#{WRITE_EXPORT}\n")
  project = Ctt::Project.new((folder / "main.ctts").to_s)
  prepared = project.prepare(folder.to_s)
  result = project.run(prepared)
  entry = prepared.exports.first
  Dir.mkdir_p(entry.path.dirname)
  runs = 5
  elapsed = Time::Span.zero
  runs.times do
    GC.collect
    started = Time.instant
    File.open(entry.path, "w") do |file|
      result.export(entry.tree).to_pretty_json(file)
      file << '\n'
    end
    elapsed += Time.instant - started
  end

  printf "%6d pages  %6d nodes  %6d KB  %9.2f ms per write\n",
    types, types * (1 + COMPONENTS), File.size(entry.path) // 1024, (elapsed / runs).total_milliseconds
end
