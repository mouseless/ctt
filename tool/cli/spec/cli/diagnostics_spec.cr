require "../spec_helper"

describe "cttt diagnostics" do
  it "reports a mistyped setting with exit code 1" do
    cwd = project_with(ERROR_SHEET)

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq(
      "main.ctts:2:3: error: unknown setting 'out-dri'; did you mean 'out-dir'? [unknown-name]\n" \
      "2 |   out-dri: \"./out\";\n" \
      "  |   ^\n",
    )
  end

  it "reports an error repeated at one place on every node with --no-group-diagnostics" do
    cwd = project_with(REPEATED_ERROR_SHEET)

    grouped = cli(["--human"], cwd)
    ungrouped = cli(["--human", "--no-group-diagnostics"], cwd)

    grouped.errors.lines.count(&.includes?("error:")).should eq(1)
    ungrouped.code.should eq(1)
    ungrouped.errors.lines.count(&.includes?("error:")).should eq(3)
    ungrouped.errors.should_not contain("more node")
  end

  it "fails on a warning with --mode production" do
    cwd = project_with(WARNING_SHEET)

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
    cwd = project_with(ERROR_SHEET)
    ENV["CTT_HYPERLINK"] = "vscode://file{path}:{line}:{column}"

    actual = cli(["--color", "always"], cwd)

    path = (cwd / "main.ctts").to_posix.to_s
    path = "/#{path}" unless path.starts_with?('/')
    actual.errors.should start_with("\e]8;;vscode://file#{path}:2:3\e\\")
  ensure
    ENV.delete("CTT_HYPERLINK")
  end

  it "takes prod for production and dev for development" do
    cwd = project_with(WARNING_SHEET)

    prod = cli(["--mode", "prod"], cwd)
    dev = cli(["--mode", "dev"], cwd)

    prod.code.should eq(1)
    dev.code.should eq(0)
  end
end
