require "../spec_helper"

describe "bake --format" do
  pending "prints one JSON document with --format json" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    expected = %({"files": ["obj/model.baked.json"], "dry": false, "diagnostics": [], "answers": []})
    JSON.parse(actual.output).should eq(JSON.parse(expected))
    actual.errors.should eq("")
    File.exists?(cwd / "obj" / "model.baked.json").should be_true
  end

  pending "prints the document as YAML with --format yaml, short lists inline" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")

    actual = cli(["--format", "yaml", "--dry"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("files: [obj/model.baked.json]\ndry: true\ndiagnostics: []\nanswers: []\n")
  end

  {
    {"16-output/001-model-values", ["inspect", "annotations", "type", "--misses"]},
    {"16-output/004-annotation-notes", ["inspect", "annotations", "method#delete::dangerous", "--misses"]},
    {"05-cross-link/003-escaped-ref", ["inspect", "annotations", "Order\\.Line", "--id"]},
    {"13-layer/008-unknown-neighbour", [] of String},
  }.each do |fixture, args|
    name = "writes YAML holding exactly the JSON's data: #{fixture} #{args.join(" ")}"
    pending name do # TEMP: until its case migrates
      cwd = project_from(fixture)
      args += ["--dry"] if args.empty?

      json = cli(args + ["--format", "json"], cwd).output
      yaml = cli(args + ["--format", "yaml"], cwd).output

      JSON.parse(YAML.parse(yaml).to_json).should eq(JSON.parse(json))
    end
  end

  it "takes yml for yaml" do
    cwd = project_from("12-export/001-export-model")

    actual = cli(["--format", "yml", "--dry"], cwd)

    actual.output.should eq(cli(["--format", "yaml", "--dry"], cwd).output)
  end

  it "asks for a format it knows" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["--format", "xml"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--format: unknown format 'xml'; use text, json or yaml\n")
  end

  pending "puts warnings in the JSON document" do # TEMP: until its case migrates
    cwd = project_from("13-layer/008-unknown-neighbour")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    JSON.parse(actual.output)["diagnostics"].as_a.map(&.["severity"]).should eq(["warning"])
    actual.errors.should eq("")
  end

  pending "puts an error in the JSON document, with exit code 1" do # TEMP: until its case migrates
    cwd = project_from("03-attribute/901-required-missing")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(1)
    document = JSON.parse(actual.output)
    document["diagnostics"][0]["severity"].should eq("error")
    document["diagnostics"][0]["hint"].as_s.should start_with("bake ")
    document["files"].should eq(JSON.parse("[]"))
    actual.errors.should eq("")
  end

  pending "puts every error in the JSON document" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "04-extension" / "921-several-errors"

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(1)
    messages = JSON.parse(actual.output)["diagnostics"].as_a.map(&.["message"].as_s)
    messages.should eq(["unknown annotation 'entty'", "unknown annotation 'dangeros'"])
  end
end
