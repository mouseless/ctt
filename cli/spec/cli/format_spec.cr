require "../spec_helper"

describe "bake --format" do
  it "prints one JSON document with --format json" do
    cwd = project_from("09-export/001-export-model")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    JSON.parse(actual.output).should eq(JSON.parse(%({"files": ["obj/model.baked.json"], "dry": false, "diagnostics": [], "answers": []})))
    actual.errors.should eq("")
    File.exists?(cwd / "obj" / "model.baked.json").should be_true
  end

  it "prints the document as YAML with --format yaml, short lists inline" do
    cwd = project_from("09-export/001-export-model")

    actual = cli(["--format", "yaml", "--dry"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("files: [obj/model.baked.json]\ndry: true\ndiagnostics: []\nanswers: []\n")
  end

  {
    {"10-output/001-model-values", ["inspect", "annotations", "type", "--misses"]},
    {"10-output/004-annotation-notes", ["inspect", "annotations", "method#delete::dangerous", "--misses"]},
    {"08-model/007-dotted-names", ["inspect", "annotations", "Order\\.Line", "--id"]},
    {"07-orders/008-unknown-neighbour", [] of String},
  }.each do |fixture, args|
    name = "writes YAML holding exactly the JSON's data: #{fixture} #{args.join(" ")}"
    it name do
      cwd = project_from(fixture)
      args += ["--dry"] if args.empty?

      json = cli(args + ["--format", "json"], cwd).output
      yaml = cli(args + ["--format", "yaml"], cwd).output

      JSON.parse(YAML.parse(yaml).to_json).should eq(JSON.parse(json))
    end
  end

  it "takes yml for yaml" do
    cwd = project_from("09-export/001-export-model")

    actual = cli(["--format", "yml", "--dry"], cwd)

    actual.output.should eq(cli(["--format", "yaml", "--dry"], cwd).output)
  end

  it "asks for a format it knows" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["--format", "xml"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--format: unknown format 'xml'; use text, json or yaml\n")
  end

  it "puts warnings in the JSON document" do
    cwd = project_from("07-orders/008-unknown-neighbour")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    JSON.parse(actual.output)["diagnostics"].as_a.map(&.["severity"]).should eq(["warning"])
    actual.errors.should eq("")
  end

  it "puts an error in the JSON document, with exit code 1" do
    cwd = project_from("01-annotations/903-missing-property")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(1)
    document = JSON.parse(actual.output)
    document["diagnostics"][0]["severity"].should eq("error")
    document["diagnostics"][0]["hint"].as_s.should start_with("bake ")
    document["files"].should eq(JSON.parse("[]"))
    actual.errors.should eq("")
  end

  it "puts every error in the JSON document" do
    cwd = CLI_FIXTURES / "00-basics" / "905-several-errors"

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(1)
    messages = JSON.parse(actual.output)["diagnostics"].as_a.map(&.["message"].as_s)
    messages.should eq(["unknown annotation 'entty'", "unknown annotation 'dangeros'"])
  end
end
