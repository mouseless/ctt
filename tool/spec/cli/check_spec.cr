require "../spec_helper"

describe "cttt check" do
  it "checks the sheets without writing, summarizing on stderr" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["check"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("")
    actual.errors.should match(/\Achecked 2 sheets in \d+\.\d ms\n\z/)
    File.exists?(cwd / ".ctt").should be_false
  end

  it "fails check on a build error" do
    cwd = CLI_FIXTURES / "16-config" / "901-unknown-setting"

    actual = cli(["check"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "main.ctts:4:3: error: unknown setting 'out-dri'; did you mean 'out-dir'? [unknown-name]\n" \
      "4 |   out-dri: \"./out\";\n" \
      "  |   ^\n",
    )
  end

  it "checks without loading either tree" do
    source = (CLI_FIXTURES / "source.schema.json").expand.to_posix
    target = (CLI_FIXTURES / "target.schema.json").expand.to_posix
    cwd = project_with(
      %(@import source schema "#{source}";\n@import source tree "./missing.json";\n) \
      %(@import target schema "#{target}";\n@import target tree "./missing.json";\n),
    )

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
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["check", "--format", "json"], cwd)

    JSON.parse(actual.output).should eq(JSON.parse(%({"files": [], "dry": false, "diagnostics": [], "answers": []})))
  end
end
