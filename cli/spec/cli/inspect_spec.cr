require "../spec_helper"

describe "bake inspect" do
  pending "inspects with --why from main.bake in the current folder" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["inspect", "type", "--why"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("why -> type Customer\n  entity\n    M±B+0000 +++ type -> main.bake:13:3\n")
  end

  pending "inspects the entry sheet given before the command" do
    cwd = CLI_FIXTURES / "09-export"

    actual = cli(["001-export-model/main.bake", "inspect", "type", "--why"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("why -> type Customer\n  entity\n    M±B+0000 +++ type -> 001-export-model/main.bake:13:3\n")
  end

  pending "puts inspect's answers in the JSON document, one per question" do
    cwd = CLI_FIXTURES / "00-basics" / "003-member-paths"

    actual = cli(["inspect", "method#delete", "dangerous", "--why", "--why-not", "--format", "json"], cwd)

    actual.code.should eq(0)
    answers = JSON.parse(actual.output)["answers"].as_a
    answers.map(&.["question"]).should eq(["why", "why-not"])
    actual.errors.should eq("")
  end

  pending "hints at --id when a target that doesn't parse is a member's full id" do
    cwd = CLI_FIXTURES / "00-basics" / "003-member-paths"

    actual = cli(["inspect", "Customer.Delete", "--why"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("target:1:1: error: unexpected character 'C'\nhint: bake inspect 'Customer.Delete' --id --why\n")
  end

  it "asks inspect for --why, --why-not or both" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["inspect", "type"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs --why, --why-not or both\n")
  end

  it "takes a target and a name, no more" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["inspect", "type", "entity", "extra", "--why"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect takes a target and a name, not 3 arguments\n")
  end

  pending "takes one selector as the target" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["inspect", "type {", "--why"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("target:1:7: error: unexpected '{' after the selector\n")
  end

  pending "asks inspect for a target" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["inspect", "--why"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("inspect needs a target, as in bake inspect 'type#order' --why\n")
  end

  it "leaves --why to inspect" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["--why", "type"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("Unknown option: --why\n")
  end

  it "writes no files when inspecting" do
    cwd = project_from("09-export/001-export-model")

    cli(["inspect", "type", "--why"], cwd)

    File.exists?(cwd / "obj").should be_false
  end

  pending "prints each stage it runs with --timings: parse, prepare, run" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["inspect", "type", "--why", "--timings"], cwd)

    actual.errors.lines.first.should match(/\Aparse \d+\.\d ms, prepare \d+\.\d ms, run \d+\.\d ms\z/)
  end
end
