require "../spec_helper"

describe "bake --format" do
  pending "prints one JSON document with --format json" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    expected = %({"files": ["obj/model.baked.json"], "dry": false, "diagnostics": [], "answers": []})
    JSON.parse(actual.output).should eq(JSON.parse(expected))
    actual.errors.should eq("")
    File.exists?(cwd / "obj" / "model.baked.json").should be_true
  end

  pending "prints the document as YAML with --format yaml, short lists inline" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["--format", "yaml", "--dry"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("files: [obj/model.baked.json]\ndry: true\ndiagnostics: []\nanswers: []\n")
  end

  {
    {"16-output/001-model-values", ["inspect", "annotations", "type", "--misses"], false},
    {"16-output/004-annotation-notes", ["inspect", "annotations", "method#delete::dangerous", "--misses"], false},
    {"05-cross-link/003-escaped-ref", ["inspect", "source", "Dotted\\.Name", "--id"], true},
    {"13-layer/008-missing-index-entry", [] of String, false},
  }.each do |fixture, args, migrated|
    name = "writes YAML holding exactly the JSON's data: #{fixture} #{args.join(" ")}"
    check = -> do
      cwd = project_from(fixture)
      args += ["--dry"] if args.empty?

      json = cli(args + ["--format", "json"], cwd).output
      yaml = cli(args + ["--format", "yaml"], cwd).output

      JSON.parse(YAML.parse(yaml).to_json).should eq(JSON.parse(json))
    end
    # TEMP: pending until its case migrates.
    migrated ? it(name) { check.call } : pending(name) { check.call }
  end

  it "takes yml for yaml" do
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["--format", "yml", "--dry"], cwd)

    actual.output.should eq(cli(["--format", "yaml", "--dry"], cwd).output)
  end

  it "asks for a format it knows" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-tree"

    actual = cli(["--format", "xml"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--format: unknown format 'xml'; use text, json or yaml\n")
  end

  pending "puts warnings in the JSON document" do # TEMP: until its case migrates
    cwd = project_from("13-layer/008-missing-index-entry")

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

  it "puts every error in the JSON document" do
    cwd = CLI_FIXTURES / "10-function" / "902-exclude-errors"

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(1)
    codes = JSON.parse(actual.output)["diagnostics"].as_a.map(&.["code"].as_s)
    codes.should eq(["call-failed", "type-mismatch", "call-failed", "unquoted-text"])
  end
end
