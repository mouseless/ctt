require "../spec_helper"

describe "cttt --format" do
  it "prints one JSON document with --format json" do
    cwd = export_project

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    expected = %({"files": [".ctt/source.json", ".ctt/target.json"], "dry": false, "diagnostics": [], "answers": []})
    JSON.parse(actual.output).should eq(JSON.parse(expected))
    actual.errors.should eq("")
    File.exists?(cwd / ".ctt" / "source.json").should be_true
  end

  it "prints the document as YAML with --format yaml, short lists inline" do
    cwd = export_project

    actual = cli(["--format", "yaml", "--dry"], cwd)

    actual.code.should eq(0)
    actual.output.should eq(
      "files: [\".ctt/source.json\", \".ctt/target.json\"]\ndry: true\ndiagnostics: []\nanswers: []\n"
    )
  end

  {
    {"values", VALUES_SHEET, ["inspect", "source", "parent", "--misses"]},
    {"marks", MARKS_SHEET, ["inspect", "source", "child::dangerous", "--misses"]},
    {"a quoted ID", QUOTED_SHEET, ["inspect", "source", "`parents/[id]`", "--id"]},
    {"a warning", WARNING_SHEET, [] of String},
  }.each do |name, sheet, args|
    it "writes YAML holding exactly the JSON's data: #{name} #{args.join(" ")}" do
      cwd = project_with(sheet)
      args += ["--dry"] if args.empty?

      json = cli(args + ["--format", "json"], cwd).output
      yaml = cli(args + ["--format", "yaml"], cwd).output

      JSON.parse(YAML.parse(yaml).to_json).should eq(JSON.parse(json))
    end
  end

  it "takes yml for yaml" do
    cwd = export_project

    actual = cli(["--format", "yml", "--dry"], cwd)

    actual.output.should eq(cli(["--format", "yaml", "--dry"], cwd).output)
  end

  it "asks for a format it knows" do
    cwd = export_project

    actual = cli(["--format", "xml"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--format: unknown format 'xml'; use text, json or yaml\n")
  end

  it "puts warnings in the JSON document" do
    cwd = project_with(WARNING_SHEET)

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    JSON.parse(actual.output)["diagnostics"].as_a.map(&.["severity"]).should eq(["warning"])
    actual.errors.should eq("")
  end

  it "puts an error in the JSON document, with exit code 1" do
    cwd = project_with(REQUIRED_SHEET)

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(1)
    document = JSON.parse(actual.output)
    document["diagnostics"][0]["severity"].should eq("error")
    document["diagnostics"][0]["hint"].as_s.should start_with("cttt ")
    document["files"].should eq(JSON.parse("[]"))
    actual.errors.should eq("")
  end

  it "puts every error in the JSON document" do
    cwd = project_with(ERRORS_SHEET)

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(1)
    codes = JSON.parse(actual.output)["diagnostics"].as_a.map(&.["code"].as_s)
    codes.should eq(["unquoted-text", "type-mismatch"])
  end
end
