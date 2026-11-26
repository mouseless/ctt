require "../spec_helper"

describe "cttt diagnostics" do
  it "reports a mistyped setting with exit code 1" do
    cwd = CLI_FIXTURES / "16-config" / "901-unknown-setting"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "main.ctts:4:3: error: unknown setting 'out-dri'; did you mean 'out-dir'? [unknown-name]\n" \
      "4 |   out-dri: \"./out\";\n" \
      "  |   ^\n",
    )
  end

  it "fails on a warning with --mode production" do
    cwd = project_from("14-layer/008-missing-index-entry")

    actual = cli(["--mode", "production"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "main.ctts:9:26: error: no tier 'dervied', so 'audit' goes last; " \
      "did you mean 'derived'? [missing-index-entry]\n" \
      "9 |     audit { index: after(dervied); }\n" \
      "  |                          ^\n",
    )
  end

  it "links locations in the format CTT_HYPERLINK gives" do
    cwd = CLI_FIXTURES / "16-config" / "901-unknown-setting"
    ENV["CTT_HYPERLINK"] = "vscode://file{path}:{line}:{column}"

    actual = cli(["--color", "always"], cwd)

    path = (cwd / "main.ctts").to_posix.to_s
    path = "/#{path}" unless path.starts_with?('/')
    actual.errors.should start_with("\e]8;;vscode://file#{path}:4:3\e\\")
  ensure
    ENV.delete("CTT_HYPERLINK")
  end

  it "fails on a skipped part's warning with --mode production" do
    cwd = project_from("99-not-supported/110-target-read")

    actual = cli(["--mode", "production"], cwd)

    actual.code.should eq(1)
    actual.errors.should contain("error: '@map' is not supported yet; skipped [not-supported]")
  end

  it "takes prod for production and dev for development" do
    cwd = project_from("14-layer/008-missing-index-entry")

    prod = cli(["--mode", "prod"], cwd)
    dev = cli(["--mode", "dev"], cwd)

    prod.code.should eq(1)
    dev.code.should eq(0)
  end
end
