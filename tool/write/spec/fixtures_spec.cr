require "./spec_helper"

SPECS_ROOT       = Path[__DIR__].parent.parent.parent / "lang" / "specs"
IGNORED_FIXTURES = Set{
  "01-tree/401-merging",
  "01-tree/903-tree-type-mismatch",
  "02-schema/903-missing-type",
  "03-attribute/003-typeless-rule",
  "03-attribute/007-auto",
  "03-attribute/008-json",
  "03-attribute/009-empty",
  "03-attribute/010-json-file",
  "03-attribute/011-json-values",
  "03-attribute/901-required-missing",
  "03-attribute/902-declaration-errors",
  "04-extension/006-json-marks",
  "04-extension/906-mark-type-syntax",
  "05-cross-link/903-ref-values",
  "06-collection/002-hash-addresses",
  "06-collection/003-json-items",
  "06-collection/902-hash-entries",
  "08-selector/121-attribute-truthiness",
  "08-selector/125-none-and-empty-operands",
  "08-selector/128-json-matchers",
  "08-selector/150-source-walks-on-target",
  "08-selector/912-selectors-on-values",
  "08-selector/921-nothing-to-cross",
  "09-declaration/003-content",
  "09-declaration/005-default",
  "09-declaration/901-bare-value",
  "09-declaration/903-bracket-list",
  "09-declaration/904-misplaced-declarations",
  "09-declaration/912-bare-json",
  "10-function/110-attr",
  "10-function/140-json",
  "10-function/191-select-values",
  "10-function/230-var",
  "10-function/902-argument-counts",
  "10-function/913-attr-errors",
  "10-function/918-json-errors",
  "10-function/938-var-run-errors",
  "10-function/941-reorder-check-errors",
  "10-function/950-text-function-errors",
  "10-function/951-concat-and-join-errors",
  "11-target/102-values",
  "11-target/911-map-check-errors",
  "13-export/001-export-tree",
  "16-config/002-custom-attribute",
  "16-config/905-setting-values",
  "16-config/906-custom-attribute-errors",
  "16-config/908-custom-attribute-syntax",
  "98-output/001-tree-values",
  "80-locale",
  "82-families",
}

# TEMP: baked's conventions as sheets, run like a case until the corpus holds
# them (misc/evals/baked-coverage/README.md). Remove with the folder: this, its
# push in `case_dirs` and its name in `case_name`.
BAKED_COVERAGE = Path[__DIR__].parent.parent.parent / "misc" / "evals" / "baked-coverage"

def case_dirs : Array(Path)
  Dir.glob((SPECS_ROOT / "**" / Ctt::Project::ENTRY).to_posix.to_s)
    .map { |entry| Path[entry].parent }
    .sort!
    .push(BAKED_COVERAGE) # TEMP
end

def case_name(dir : Path) : String
  return "baked-coverage" if dir == BAKED_COVERAGE # TEMP

  dir.relative_to(SPECS_ROOT).to_posix.to_s
end

def case_warnings(dir : Path) : Array(Ctt::Diagnostics::Diagnostic)
  project = project_in(dir)
  prepared = project.prepare(dir.to_s)

  prepared.program.warnings + project.run(prepared).checks.warnings
end

def error_case?(dir : Path) : Bool
  File.exists?(dir / "error.txt") || File.exists?(dir / "error.yml")
end

def project_in(dir : Path) : Ctt::Project
  Ctt::Project.new(Ctt::Project.entry_in(dir.to_s))
end

def run_case(dir : Path) : Ctt::Transforming::Result
  project_in(dir).run(relative_to: dir.to_s)
end

def trees(run : Ctt::Transforming::Result, expected : JSON::Any) : JSON::Any
  JSON::Any.new(expected.as_h.keys.to_h do |name|
    exported = Ctt::Trees::TreeName.parse?(name).try { |tree| run.export(tree) }
    {name, exported || JSON::Any.new(nil)}
  end)
end

record Inquiry,
  command : String,
  question : Ctt::Diagnostics::Question,
  extra : Bool = false,
  limit : Int32 = Ctt::Output::Explainer::LIMIT

def inquiry(command : String) : Inquiry
  words = Process.parse_arguments_posix(command)
  raise "Not an inspect command: #{command}" unless words[0, 2] == ["cttt", "inspect"]

  words = words[2..]
  limit = words.index("--limit").try { |at| words.delete_at(at, 2)[1].to_i }
  narrowed = words.index("--misses").try do |at|
    words.delete_at(at + 1) if words[at + 1]?.try { |next_word| !next_word.starts_with?("--") }
  end
  flags, positionals = words.partition(&.starts_with?("--"))
  target = positionals.shift
  question = Ctt::Diagnostics::Question.new(
    target,
    positionals[0],
    flags.includes?("--id"),
    flags.includes?("--misses"),
    narrowed,
  )

  Inquiry.new(command, question, positionals.size > 1, limit || Ctt::Output::Explainer::LIMIT)
end

def answer(dir : Path, asked : Inquiry) : Ctt::Output::Answer
  raise "One selector, its ::x the attribute: #{asked.command}" if asked.extra

  project_in(dir).run(relative_to: dir.to_s, traced: true).inspect(asked.question, asked.limit)
end

def transcripts(dir : Path, file : String) : Array({Inquiry, String})
  path = dir / file
  return [] of {Inquiry, String} unless File.exists?(path)

  runs = [] of {Inquiry, String}
  File.read(path).split(/^\$ /m).reject(&.empty?).each do |block|
    command, _, output = block.partition('\n')
    runs << {inquiry(command), output.rstrip}
  end

  runs
end

def rendered(dir : Path, asked : Inquiry, styled : Bool) : String
  text = Ctt::Output::AnswerText.new(Ctt::Output::Paint.new(styled, dir))

  text.render(answer(dir, asked))
end

def inspections(dir : Path) : Array({Inquiry, JSON::Any})
  return [] of {Inquiry, JSON::Any} unless File.exists?(dir / "inspect.yml")

  expectations(dir, "inspect.yml").as_a.map { |entry| {inquiry(entry["command"].as_s), entry} }
end

def answers_json(dir : Path, asked : Inquiry) : JSON::Any
  JSON.parse(JSON.build { |json| json.array { Ctt::Output::AnswerJson.new(json).write(answer(dir, asked)) } })
end

def hash_orders(run : Ctt::Transforming::Result, actual : JSON::Any, expected : JSON::Any) : Array(String)
  found = [] of String
  expected.as_h.each do |name, tree|
    schema = Ctt::Trees::TreeName.parse?(name).try(&.tree(run).schema) || next
    hash_orders(actual[name], tree, schema.root, schema, name, found)
  end

  found
end

def hash_orders(
  actual : JSON::Any, expected : JSON::Any,
  node_type : Ctt::Schemas::NodeType, schema : Ctt::Schemas::Schema,
  path : String, found : Array(String),
) : Nil
  have = actual.as_h? || return
  want = expected.as_h? || return
  want.each do |key, value|
    attribute = node_type.attribute(key) || next
    held = have[key]? || next
    child = schema.node_type(attribute)
    if attribute.collection.hash?
      got = held.as_h? || next
      wanted = value.as_h? || next
      found << "#{path}/#{key}: #{got.keys} for #{wanted.keys}" if got.keys != wanted.keys
      child.try { |type| wanted.each { |entry, item| got[entry]?.try { |held_item| hash_orders(held_item, item, type, schema, "#{path}/#{key}/#{entry}", found) } } }
    elsif child && (items = held.as_a?) && (patterns = value.as_a?)
      items.zip?(patterns).each_with_index { |(item, pattern), at| pattern.try { |want_item| hash_orders(item, want_item, child, schema, "#{path}/#{key}/#{at}", found) } }
    elsif child
      hash_orders(held, value, child, schema, "#{path}/#{key}", found)
    end
  end
end

def matching(actual : JSON::Any, expectation : JSON::Any) : JSON::Any
  match = expectation["match"]?.try(&.as_s)
  return trimmed(actual, expectation["expected"]) unless match

  raise "Unknown match '#{match}'" unless match == "exact"

  actual
end

def trimmed(actual : JSON::Any, expected : JSON::Any) : JSON::Any
  if (have = actual.as_h?) && (want = expected.as_h?)
    JSON::Any.new(
      want.keys.to_h { |key| {key, have.has_key?(key) ? trimmed(have[key], want[key]) : JSON::Any.new(nil)} },
    )
  elsif (items = actual.as_a?) && (patterns = expected.as_a?)
    JSON::Any.new(patterns.empty? ? items : matched(items, patterns))
  else
    actual
  end
end

def matched(have : Array(JSON::Any), want : Array(JSON::Any)) : Array(JSON::Any)
  start = 0
  want.map do |pattern|
    index = (start...have.size).find { |candidate| trimmed(have[candidate], pattern) == pattern } || start
    next JSON::Any.new("(missing)") unless have[index]?

    start = index + 1
    trimmed(have[index], pattern)
  end
end

def failure(dir : Path) : Array(Ctt::Diagnostics::Diagnostic)
  run_case(dir)

  raise "expected the run to fail"
rescue error : Ctt::Error
  [error.diagnostic]
rescue errors : Ctt::Errors
  errors.diagnostics
end

def expectations(dir : Path, file : String) : JSON::Any
  JSON.parse(YAML.parse(File.read(dir / file)).to_json)
end

def diagnostics_text(diagnostics : Array(Ctt::Diagnostics::Diagnostic), dir : Path, styled : Bool) : String
  paint = Ctt::Output::Paint.new(styled, dir)

  diagnostics.join('\n') { |shown| Ctt::Output::DiagnosticText.new(shown, paint).to_s }
end

def fixture(
  dir : Path,
  name : String = case_name(dir),
  &block : Path ->
)
  if IGNORED_FIXTURES.includes?(case_name(dir))
    pending(name) { }
  else
    it(name) { block.call(dir) }
  end
end

def inspect_fixtures(dir : Path) : Nil
  inspections(dir).each do |asked, expectation|
    fixture(dir, "#{case_name(dir)} #{asked.command}") do
      if error = expectation["error"]?
        raised = expect_raises(Ctt::Error) { answer(dir, asked) }

        actual = trimmed(JSON.parse(raised.diagnostic.to_json), error)

        actual.should eq(error)
      else
        actual = matching(answers_json(dir, asked), expectation)

        actual.should eq(expectation["expected"])
      end
    end
  end
end

describe "Fixtures" do
  case_dirs.reject { |dir| error_case?(dir) }.each do |dir|
    if File.exists?(dir / "tree.yml")
      fixture(dir) do
        expectation = expectations(dir, "tree.yml")
        run = run_case(dir)
        expected = expectation["expected"]

        actual = matching(trees(run, expected), expectation)

        actual.should eq(expected)
        hash_orders(run, actual, expected).should be_empty
      end
    else
      fixture(dir, "#{case_name(dir)} runs") { run_case(dir) }
    end

    inspect_fixtures(dir)

    if File.exists?(dir / "warnings.yml")
      fixture(dir, "#{case_name(dir)} warnings.yml") do
        warnings = case_warnings(dir)
        expectation = expectations(dir, "warnings.yml")

        actual = matching(JSON.parse(warnings.to_json), expectation)

        actual.should eq(expectation["expected"])
      end
    elsif !File.exists?(dir / "warnings.txt")
      fixture(dir, "#{case_name(dir)} no warnings") do
        warnings = case_warnings(dir)

        warnings.map(&.to_s).should be_empty
      end
    end

    transcripts(dir, "inspect.txt").each do |asked, expected|
      fixture(dir, "#{case_name(dir)} #{asked.command}, text") do
        actual = rendered(dir, asked, false)

        actual.should eq(expected)
      end
    end

    transcripts(dir, "inspect.styled.txt").each do |asked, expected|
      fixture(dir, "#{case_name(dir)} #{asked.command}, styled") do
        actual = rendered(dir, asked, true)

        actual.should eq(styled(expected, dir))
      end
    end

    if File.exists?(dir / "warnings.txt")
      fixture(dir, "#{case_name(dir)} warnings") do
        actual = diagnostics_text(case_warnings(dir), dir, false)

        actual.should eq(File.read(dir / "warnings.txt").chomp)
      end

      fixture(dir, "#{case_name(dir)} warnings, styled") do
        actual = diagnostics_text(case_warnings(dir), dir, true)

        actual.should eq(styled(File.read(dir / "warnings.styled.txt").chomp, dir))
      end
    end
  end

  case_dirs.select { |dir| error_case?(dir) }.each do |dir|
    inspect_fixtures(dir)

    if File.exists?(dir / "error.yml")
      fixture(dir) do
        expectation = expectations(dir, "error.yml")
        expected = expectation["expected"]
        diagnostics = JSON.parse(failure(dir).to_json).as_a
        diagnostics.size.should eq(expected.as_a?.try(&.size) || 1)

        actual = matching(expected.as_a? ? JSON::Any.new(diagnostics) : diagnostics.first, expectation)

        actual.should eq(expected)
      end
    end
    next unless File.exists?(dir / "error.txt")

    fixture(dir, "#{case_name(dir)}, text") do
      expected = File.read(dir / "error.txt").chomp

      actual = diagnostics_text(failure(dir), dir, false)

      actual.should eq(expected)
    end

    fixture(dir, "#{case_name(dir)}, styled") do
      expected = styled(File.read(dir / "error.styled.txt").chomp, dir)

      actual = diagnostics_text(failure(dir), dir, true)

      actual.should eq(expected)
    end
  end
end
