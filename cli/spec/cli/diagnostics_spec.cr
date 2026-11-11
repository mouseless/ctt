require "../spec_helper"

describe "bake diagnostics" do
  pending "reports a mistyped setting with exit code 1" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "15-config" / "901-unknown-setting"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:2:3: error: unknown setting 'ordr'; did you mean 'order'?\n")
  end

  pending "fails on a warning with --mode production" do # TEMP: until its case migrates
    cwd = project_from("13-layer/008-missing-index-entry")

    actual = cli(["--mode", "production"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:8:20: error: no layer 'compliance'; 'audit' goes last\n")
  end

  pending "links locations in the format BAKE_HYPERLINK gives" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "15-config" / "901-unknown-setting"
    ENV["BAKE_HYPERLINK"] = "vscode://file{path}:{line}:{column}"

    actual = cli(["--color", "always"], cwd)

    actual.errors.should start_with("\e]8;;vscode://file#{cwd / "main.bake"}:2:3\e\\")
  ensure
    ENV.delete("BAKE_HYPERLINK")
  end

  pending "takes prod for production and dev for development" do # TEMP: until its case migrates
    cwd = project_from("13-layer/008-missing-index-entry")

    prod = cli(["--mode", "prod"], cwd)
    dev = cli(["--mode", "dev"], cwd)

    prod.code.should eq(1)
    dev.code.should eq(0)
  end
end
