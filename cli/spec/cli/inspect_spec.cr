require "../spec_helper"

describe "bake inspect" do
  it "inspects what hit, from main.bake in the current folder" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect", "source", "node"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("node Exported\n+ flag\n    M~B+0000 ~~~ true node -> main.bake:14:3\n")
  end

  it "inspects the entry sheet given before the command" do
    cwd = CLI_FIXTURES / "12-export"

    actual = cli(["001-export-tree/main.bake", "inspect", "source", "node"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("node Exported\n+ flag\n    M~B+0000 ~~~ true node -> 001-export-tree/main.bake:14:3\n")
  end

  it "puts inspect's answer in the JSON document, misses included with --misses" do
    cwd = CLI_FIXTURES / "98-output" / "004-mark-notes"

    actual = cli(["inspect", "source", "child::dangerous", "--misses", "--format", "json"], cwd)

    actual.code.should eq(0)
    answers = JSON.parse(actual.output)["answers"].as_a
    answers.map { |answer| {answer["target"], answer["selector"], answer["misses"]} }.should eq(
      [{"source", "child::dangerous", true}],
    )
    actual.errors.should eq("")
  end

  it "hints at --id when a selector that doesn't parse is a node's ref ID" do
    cwd = CLI_FIXTURES / "98-output" / "009-id-hint"

    actual = cli(["inspect", "source", "Customer.Name"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "selector:1:1: error: expected a selector, found end of file [syntax-error]\n" \
      "hint: bake inspect source 'Customer.Name' --id\n",
    )
  end

  it "answers a run that fails only at its end, as a required-missing hint asks" do
    cwd = CLI_FIXTURES / "98-output" / "901-error-hint"

    actual = cli(["inspect", "source", "Order.xa0d529::path", "--id", "--misses"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("held Order.xa0d529\n- path\n    (no rule gives path)\n")
    actual.errors.should eq("")
  end

  it "asks inspect for its target first" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect", "type"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a target first, as in bake inspect source 'class'\n")
  end

  it "asks inspect for its target before a rule's location too" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect", "main.bake:14:3"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a target first, as in bake inspect source 'class'\n")
  end

  it "asks inspect for a selector after its target" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect", "source"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a selector, as in bake inspect source 'class#order'\n")
  end

  it "says a target bake doesn't build yet isn't supported" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect", "map", "node"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("target: error: 'inspect map' is not supported yet [not-supported]\n")
  end

  it "says a target bake doesn't build yet isn't supported, for a rule's location too" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect", "map", "main.bake:14:3"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("target: error: 'inspect map' is not supported yet [not-supported]\n")
  end

  it "takes a target and a selector, no more, as '::x' names an attribute" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect", "source", "node", "flag"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect takes a target and a selector, not 3 arguments\n")
  end

  it "takes one selector" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect", "source", "node {"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("selector:1:6: error: unexpected '{' after the selector [syntax-error]\n")
  end

  it "asks inspect for a target" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a target, as in bake inspect source 'class#order'\n")
  end

  it "leaves --misses to inspect" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["--misses", "type"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("Unknown option: --misses\n")
  end

  it "writes no files when inspecting" do
    cwd = project_from("12-export/001-export-tree")

    cli(["inspect", "source", "node"], cwd)

    File.exists?(cwd / ".baked").should be_false
  end

  it "prints each stage it runs with --timings: parse, prepare, run" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect", "source", "node", "--timings"], cwd)

    actual.errors.lines.first.should match(/\Aparse \d+\.\d ms, prepare \d+\.\d ms, run \d+\.\d ms\z/)
  end

  it "stops the answer at --limit lines" do
    cwd = CLI_FIXTURES / "98-output" / "004-mark-notes"

    actual = cli(["inspect", "source", "child::dangerous", "--misses", "--limit", "1"], cwd)

    actual.code.should eq(0)
    actual.output.lines.last.should eq("(stopped at 1 line; narrow the selector or raise --limit)")
  end

  it "takes a number of lines above 0 for --limit" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["inspect", "source", "node", "--limit", "0"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--limit takes a number of lines above 0, not '0'\n")
  end
end
