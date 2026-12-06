require "../spec_helper"

describe "cttt check" do
  it "checks the sheets without writing, summarizing on stderr" do
    cwd = export_project

    actual = cli(["check"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("")
    actual.errors.should match(/\Achecked 2 sheets in \d+\.\d ms\n\z/)
    File.exists?(cwd / ".ctt").should be_false
  end

  it "fails check on a build error" do
    cwd = project_with(ERROR_SHEET)

    actual = cli(["check"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "main.ctts:2:3: error: unknown setting 'out-dri'; did you mean 'out-dir'? [unknown-name]\n" \
      "2 |   out-dri: \"./out\";\n" \
      "  |   ^\n",
    )
  end

  it "checks without loading either tree" do
    cwd = project_of({
      "main.ctts" => %(@import source schema "./source.schema.json";\n@import source tree "./missing.json";\n) \
                     %(@import target schema "./target.schema.json";\n@import target tree "./missing.json";\n),
      "source.schema.json" => SOURCE_SCHEMA_JSON,
      "target.schema.json" => TARGET_SCHEMA_JSON,
    })

    checked = cli(["check"], cwd)
    run = cli([] of String, cwd)

    checked.code.should eq(0)
    run.code.should eq(1)
  end

  it "fails check on a faulty target schema" do
    cwd = project_with(%(@target schema {\n  outer { note: strng?; }\n}\n))

    actual = cli(["check"], cwd)

    actual.code.should eq(1)
    actual.errors.should contain("unknown type 'strng'")
  end

  it "prints check's document with --format json" do
    cwd = export_project

    actual = cli(["check", "--format", "json"], cwd)

    JSON.parse(actual.output).should eq(JSON.parse(%({"files": [], "dry": false, "diagnostics": [], "answers": []})))
  end
end
