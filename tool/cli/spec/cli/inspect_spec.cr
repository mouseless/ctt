require "../spec_helper"

describe "cttt inspect" do
  it "inspects what hit, from main.ctts in the current folder" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect", "source", "parent"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("parent Exported\n+ flag\n    M~B+0000 ~~~ true - parent -> main.ctts:17:3\n")
  end

  it "inspects the entry sheet given before the command" do
    cwd = CLI_FIXTURES / "13-export"

    actual = cli(["001-export-tree/main.ctts", "inspect", "source", "parent"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("parent Exported\n+ flag\n    M~B+0000 ~~~ true - parent -> 001-export-tree/main.ctts:17:3\n")
  end

  it "puts inspect's answer in the JSON document, misses included with --misses" do
    cwd = CLI_FIXTURES / "98-output" / "004-mark-notes"

    actual = cli(["inspect", "source", "child::dangerous", "--misses", "--format", "json"], cwd)

    actual.code.should eq(0)
    answers = JSON.parse(actual.output)["answers"].as_a
    answers.map { |answer| {answer["rule-kind"], answer["selector"], answer["misses"]} }.should eq(
      [{"source", "child::dangerous", true}],
    )
    actual.errors.should eq("")
  end

  it "reads the selector after --misses" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect", "map", "outer", "--misses", "outer::flag", "--format", "json"], cwd)

    actual.code.should eq(0)
    answer = JSON.parse(actual.output)["answers"][0]
    {answer["selector"], answer["misses"], answer["misses-selector"]}.should eq({"outer", true, "outer::flag"})
  end

  it "needs a selector before --misses takes one" do
    cwd = CLI_FIXTURES / "98-output" / "004-mark-notes"

    actual = cli(["inspect", "source", "--misses", "child::dangerous"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a selector, as in cttt inspect source 'class#order'\n")
  end

  it "hints at --id when a selector that doesn't parse is a node's ref ID" do
    cwd = CLI_FIXTURES / "98-output" / "009-id-hint"

    actual = cli(["inspect", "source", "Customer/Name"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "selector:1:1: error: unexpected character 'C' [unexpected-character]\n" \
      "  hint: cttt inspect source 'Customer/Name' --id\n",
    )
  end

  it "names a given entry in its --id hint" do
    actual = cli(["98-output/009-id-hint", "inspect", "source", "Customer/Name"], CLI_FIXTURES)

    actual.code.should eq(1)
    actual.errors.should end_with("  hint: cttt 98-output/009-id-hint inspect source 'Customer/Name' --id\n")
  end

  it "hints at --id on a target too, the ref ID being its source's" do
    cwd = CLI_FIXTURES / "09-declaration" / "004-node-content"

    actual = cli(["inspect", "target", "Parent/C"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "selector:1:1: error: unexpected character 'P' [unexpected-character]\n" \
      "  hint: cttt inspect target 'Parent/C' --id\n",
    )
  end

  it "answers a run that fails only at its end, as a required-missing hint asks" do
    cwd = CLI_FIXTURES / "98-output" / "901-error-hint"

    actual = cli(["inspect", "source", "Order/xa0d529::path", "--id", "--misses"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("held Order/xa0d529\n- path\n    (no rule touches 'path')\n")
    actual.errors.should eq("")
  end

  it "asks inspect for its rule kind first" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect", "type"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a rule kind first, as in cttt inspect source 'class'\n")
  end

  it "asks inspect for its rule kind before a rule's location too" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect", "main.ctts:17:3"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a rule kind first, as in cttt inspect source 'class'\n")
  end

  it "asks inspect for a selector after its rule kind" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect", "source"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a selector, as in cttt inspect source 'class#order'\n")
  end

  it "inspects a rule by its location given as an absolute path" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect", "source", (cwd / "main.ctts").expand.to_s + ":17:3"], cwd)

    actual.code.should eq(0)
    actual.output.should contain("main.ctts:17:3")
  end

  it "inspects target rules by a selector, a ref ID with --id, or a rule's location" do
    cwd = CLI_FIXTURES / "00-sheet" / "101-require"

    [["outer#set-by-base::from"], ["SetByBase", "--id"], ["base.ctts:37:3"]].each do |asked|
      actual = cli(["inspect", "target"] + asked, cwd)

      actual.code.should eq(0)
      actual.output.should_not be_empty
    end
  end

  it "inspects map rules by a selector, a ref ID with --id, or a rule's location" do
    cwd = CLI_FIXTURES / "11-target" / "101-map-rule"

    [["outer::held"], ["First", "--id"], ["main.ctts:33:3"]].each do |asked|
      actual = cli(["inspect", "map"] + asked, cwd)

      actual.code.should eq(0)
      actual.output.should_not be_empty
    end
  end

  it "takes a rule kind and a selector, no more, as '::x' names an attribute" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect", "source", "parent", "flag"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect takes a rule kind and a selector, not 3 arguments\n")
  end

  it "takes one selector" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect", "source", "parent {"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("selector:1:8: error: unexpected '{' after the selector [syntax-error]\n")
  end

  it "asks inspect for its rule kind" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a rule kind, as in cttt inspect source 'class#order'\n")
  end

  it "leaves --misses to inspect" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["--misses", "type"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("Unknown option: --misses\n")
  end

  it "writes no files when inspecting" do
    cwd = project_from("13-export/001-export-tree")

    cli(["inspect", "source", "parent"], cwd)

    File.exists?(cwd / ".ctt").should be_false
  end

  it "prints each stage it runs with --timings: parse, prepare, run" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect", "source", "parent", "--timings"], cwd)

    actual.errors.lines.first.should match(/\Aparse \d+\.\d ms, prepare \d+\.\d ms, run \d+\.\d ms\z/)
  end

  it "stops the answer at --limit lines" do
    cwd = CLI_FIXTURES / "98-output" / "004-mark-notes"

    actual = cli(["inspect", "source", "child::dangerous", "--misses", "--limit", "1"], cwd)

    actual.code.should eq(0)
    actual.output.lines.last.should eq("(stopped at 1 line; narrow the selector or raise --limit)")
  end

  it "takes a number of lines above 0 for --limit" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["inspect", "source", "parent", "--limit", "0"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--limit takes a number of lines above 0, not '0'\n")
  end
end
