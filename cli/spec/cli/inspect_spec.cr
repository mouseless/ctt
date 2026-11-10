require "../spec_helper"

describe "bake inspect" do
  pending "inspects what hit, from main.bake in the current folder" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["inspect", "annotations", "type"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("type Customer\n+ entity\n    M±B+0000 +++ type -> main.bake:13:3\n")
  end

  pending "inspects the entry sheet given before the command" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "12-export"

    actual = cli(["001-export-model/main.bake", "inspect", "annotations", "type"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("type Customer\n+ entity\n    M±B+0000 +++ type -> 001-export-model/main.bake:13:3\n")
  end

  pending "puts inspect's answer in the JSON document, misses included with --misses" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "08-selector" / "001-member-paths"

    actual = cli(["inspect", "annotations", "method#delete::dangerous", "--misses", "--format", "json"], cwd)

    actual.code.should eq(0)
    answers = JSON.parse(actual.output)["answers"].as_a
    answers.map { |answer| {answer["target"], answer["selector"], answer["misses"]} }.should eq(
      [{"annotations", "method#delete::dangerous", true}],
    )
    actual.errors.should eq("")
  end

  pending "hints at --id when a selector that doesn't parse is a member's ref ID" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "08-selector" / "001-member-paths"

    actual = cli(["inspect", "annotations", "Customer.Delete"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "selector:1:1: error: unexpected character 'C'\nhint: bake inspect annotations 'Customer.Delete' --id\n",
    )
  end

  it "asks inspect for its target first" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["inspect", "type"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a target first, as in bake inspect annotations 'type'\n")
  end

  pending "says a target bake doesn't build yet isn't supported" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["inspect", "relations", "type"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("target: error: 'inspect relations' is not supported yet\n")
  end

  pending "takes a target, a selector and a property, no more" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["inspect", "annotations", "type", "entity", "extra"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect takes a target, a selector and a property, not 4 arguments\n")
  end

  pending "takes one selector" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["inspect", "annotations", "type {"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("selector:1:6: error: unexpected '{' after the selector\n")
  end

  it "asks inspect for a target" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["inspect"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a target, as in bake inspect annotations 'type#order'\n")
  end

  it "leaves --misses to inspect" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["--misses", "type"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("Unknown option: --misses\n")
  end

  it "writes no files when inspecting" do
    cwd = project_from("12-export/001-export-model")

    cli(["inspect", "annotations", "type"], cwd)

    File.exists?(cwd / "obj").should be_false
  end

  pending "prints each stage it runs with --timings: parse, prepare, run" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["inspect", "annotations", "type", "--timings"], cwd)

    actual.errors.lines.first.should match(/\Aparse \d+\.\d ms, prepare \d+\.\d ms, run \d+\.\d ms\z/)
  end

  pending "stops the answer at --limit lines" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "16-output" / "004-annotation-notes"

    actual = cli(["inspect", "annotations", "parameter#id::key", "--misses", "--limit", "1"], cwd)

    actual.code.should eq(0)
    actual.output.lines.last.should eq("(stopped at 1 line; narrow the selector or raise --limit)")
  end

  it "takes a number of lines above 0 for --limit" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["inspect", "annotations", "type", "--limit", "0"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--limit takes a number of lines above 0, not '0'\n")
  end
end
