require "../spec_helper"

describe "bake check" do
  pending "checks the sheets without writing, summarizing on stderr" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")

    actual = cli(["check"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("")
    actual.errors.should match(/\Achecked 1 sheet in \d+\.\d ms\n\z/)
    File.exists?(cwd / "obj").should be_false
  end

  pending "fails check on a build error" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "15-config" / "901-unknown-setting"

    actual = cli(["check"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:2:3: error: unknown setting 'ordr'; did you mean 'order'?\n")
  end

  pending "checks without loading the model" do # TEMP: until its case migrates
    schema = (CLI_FIXTURES / "source.schema.json").expand
    cwd = project_with(%(define metamodel { src: "#{schema}"; }\ndefine model { src: "./missing.json"; }\n))

    checked = cli(["check"], cwd)
    run = cli([] of String, cwd)

    checked.code.should eq(0)
    run.code.should eq(1)
  end

  pending "prints check's document with --format json" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")

    actual = cli(["check", "--format", "json"], cwd)

    JSON.parse(actual.output).should eq(JSON.parse(%({"files": [], "dry": false, "diagnostics": [], "answers": []})))
  end
end
