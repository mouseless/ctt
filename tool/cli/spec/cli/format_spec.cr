require "../spec_helper"

describe "cttt --format" do
  it "prints one JSON document with --format json" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    expected = %({"files": [".ctt/source.json", ".ctt/target.json"], "dry": false, "diagnostics": [], "answers": []})
    JSON.parse(actual.output).should eq(JSON.parse(expected))
    actual.errors.should eq("")
    File.exists?(cwd / ".ctt" / "source.json").should be_true
  end

  it "prints the document as YAML with --format yaml, short lists inline" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--format", "yaml", "--dry"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("files: [\".ctt/source.json\", \".ctt/target.json\"]\ndry: true\ndiagnostics: []\nanswers: []\n")
  end

  {
    {"98-output/001-tree-values", ["inspect", "source", "parent", "--misses"]},
    {"98-output/004-mark-notes", ["inspect", "source", "child::dangerous", "--misses"]},
    {"05-cross-link/003-quoted-ref", ["inspect", "source", "`parents/[id]`", "--id"]},
    {"14-layer/008-missing-index-entry", [] of String},
  }.each do |fixture, args|
    it "writes YAML holding exactly the JSON's data: #{fixture} #{args.join(" ")}" do
      cwd = project_from(fixture)
      args += ["--dry"] if args.empty?

      json = cli(args + ["--format", "json"], cwd).output
      yaml = cli(args + ["--format", "yaml"], cwd).output

      JSON.parse(YAML.parse(yaml).to_json).should eq(JSON.parse(json))
    end
  end

  it "takes yml for yaml" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--format", "yml", "--dry"], cwd)

    actual.output.should eq(cli(["--format", "yaml", "--dry"], cwd).output)
  end

  it "asks for a format it knows" do
    cwd = CLI_FIXTURES / "13-export" / "001-export-tree"

    actual = cli(["--format", "xml"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--format: unknown format 'xml'; use text, json or yaml\n")
  end

  it "puts warnings in the JSON document" do
    cwd = project_from("14-layer/008-missing-index-entry")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    JSON.parse(actual.output)["diagnostics"].as_a.map(&.["severity"]).should eq(["warning"])
    actual.errors.should eq("")
  end

  it "puts an error in the JSON document, with exit code 1" do
    cwd = project_from("03-attribute/901-required-missing")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(1)
    document = JSON.parse(actual.output)
    document["diagnostics"][0]["severity"].should eq("error")
    document["diagnostics"][0]["hint"].as_s.should start_with("cttt ")
    document["files"].should eq(JSON.parse("[]"))
    actual.errors.should eq("")
  end

  it "puts every error in the JSON document" do
    cwd = CLI_FIXTURES / "10-function" / "928-remove-errors"

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(1)
    codes = JSON.parse(actual.output)["diagnostics"].as_a.map(&.["code"].as_s)
    codes.should eq([
      "call-failed", "type-mismatch", "call-failed", "unquoted-text", "type-mismatch", "type-mismatch", "type-mismatch",
      "call-failed", "type-mismatch", "call-failed", "type-mismatch",
      "call-failed", "type-mismatch", "call-failed", "unquoted-text", "fill-outside-map", "type-mismatch",
      "fill-outside-map", "call-failed", "type-mismatch", "call-failed", "type-mismatch",
      "fill-outside-map",
    ])
  end
end
