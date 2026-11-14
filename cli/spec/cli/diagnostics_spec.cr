require "../spec_helper"

describe "bake diagnostics" do
  it "reports a mistyped setting with exit code 1" do
    cwd = CLI_FIXTURES / "15-config" / "901-unknown-setting"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.ctts:4:3: error: unknown setting 'out-dri'; did you mean 'out-dir'? [unknown-name]\n")
  end

  it "fails on a warning with --mode production" do
    cwd = project_from("13-layer/008-missing-index-entry")

    actual = cli(["--mode", "production"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "main.ctts:9:26: error: no tier 'theem', so 'audit' goes last; did you mean 'theme'? [missing-index-entry]\n",
    )
  end

  it "links locations in the format BAKE_HYPERLINK gives" do
    cwd = CLI_FIXTURES / "15-config" / "901-unknown-setting"
    ENV["BAKE_HYPERLINK"] = "vscode://file{path}:{line}:{column}"

    actual = cli(["--color", "always"], cwd)

    actual.errors.should start_with("\e]8;;vscode://file#{cwd / "main.ctts"}:4:3\e\\")
  ensure
    ENV.delete("BAKE_HYPERLINK")
  end

  it "takes prod for production and dev for development" do
    cwd = project_from("13-layer/008-missing-index-entry")

    prod = cli(["--mode", "prod"], cwd)
    dev = cli(["--mode", "dev"], cwd)

    prod.code.should eq(1)
    dev.code.should eq(0)
  end
end
