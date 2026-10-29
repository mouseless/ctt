require "./spec_helper"

describe Bake::CLI do
  it "answers --why from main.bake in the current folder" do
    cwd = CLI_FIXTURES / "05-config" / "001-model-and-emit"

    actual = cli(["--why", ":type"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("why -> type Customer\n  entity\n    -BBA+0000 +++ :type -> main.bake:11:3\n")
  end

  it "reads the entry sheet it's given" do
    cwd = CLI_FIXTURES / "05-config"

    actual = cli(["001-model-and-emit/main.bake", "--why", ":type"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("why -> type Customer\n  entity\n    -BBA+0000 +++ :type -> 001-model-and-emit/main.bake:11:3\n")
  end

  it "reports a mistyped setting with exit code 1" do
    cwd = CLI_FIXTURES / "05-config" / "901-unknown-setting"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:2:3: error: unknown setting 'modle'; did you mean 'model'?\n")
  end

  it "asks for an entry sheet when there is no main.bake" do
    cwd = scratch_dir

    actual = cli([] of String, cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("No main.bake here; pass an entry sheet\n")
  end

  it "asks for an entry sheet that exists" do
    cwd = scratch_dir

    actual = cli(["nope.bake"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("No sheet 'nope.bake'\n")
  end

  it "fails on a warning with --mode prod" do
    cwd = project_from("07-orders/008-unknown-neighbour")

    actual = cli(["--mode", "prod"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:3:20: error: no layer 'compliance'; 'audit' goes last\n")
    File.exists?(cwd / ".baked").should be_false
  end

  it "links locations in the format BAKE_HYPERLINK gives" do
    cwd = CLI_FIXTURES / "05-config" / "901-unknown-setting"
    ENV["BAKE_HYPERLINK"] = "vscode://file{path}:{line}:{column}"

    actual = cli(["--color", "always"], cwd)

    actual.errors.should start_with("\e]8;;vscode://file#{cwd / "main.bake"}:2:3\e\\")
  ensure
    ENV.delete("BAKE_HYPERLINK")
  end

  it "asks --why-not what the member should have got" do
    cwd = CLI_FIXTURES / "05-config" / "001-model-and-emit"

    actual = cli(["--why-not", ":type"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--why-not: name what it should have got, as in --why-not ':method#approve' dangerous, or pass --show-every-miss\n")
  end

  it "asks for a mode it knows" do
    cwd = CLI_FIXTURES / "05-config" / "001-model-and-emit"

    actual = cli(["--mode", "prd"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--mode: unknown mode 'prd'; use dev or prod\n")
  end

  it "asks for a colour setting it knows" do
    cwd = CLI_FIXTURES / "05-config" / "001-model-and-emit"

    actual = cli(["--color", "sometimes"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--color: unknown setting 'sometimes'; use auto, always or never\n")
  end

  it "reports an unknown emit with exit code 1" do
    cwd = project_with("config {\n  emit: modl;\n}\n")

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:2:9: error: unknown emit 'modl'; did you mean 'model'?\n")
  end

  it "writes emitted files under .baked where it runs" do
    cwd = project_from("05-config/001-model-and-emit")

    actual = cli([] of String, cwd)

    actual.output.should eq("wrote .baked/model.baked.json\n")
    File.exists?(cwd / ".baked" / "model.baked.json").should be_true
  end

  it "creates files the group can write, so people sharing a project can rerun it" do
    cwd = project_from("05-config/001-model-and-emit")
    # Bake asks for 0o666 and the umask decides; a shared setup uses 002, while
    # CI runners default to 022.
    umask = LibC.umask(0o002)

    begin
      cli([] of String, cwd)
    ensure
      LibC.umask(umask)
    end

    actual = File.info(cwd / ".baked" / "model.baked.json").permissions
    actual.includes?(File::Permissions::GroupWrite).should be_true
  end

  it "reports a file it can't write instead of crashing" do
    cwd = project_from("05-config/001-model-and-emit")
    Dir.mkdir(cwd / ".baked")
    File.chmod(cwd / ".baked", 0o555)

    actual = cli([] of String, cwd)

    File.chmod(cwd / ".baked", 0o755)
    actual.code.should eq(1)
    actual.errors.should eq(".baked/model.baked.json: error: can't write the file: Permission denied\n")
  end

  it "summarizes a run on stderr" do
    cwd = project_from("05-config/001-model-and-emit")

    actual = cli([] of String, cwd)

    actual.errors.should match(/\Abaked 1 sheet into 1 file in \d+\.\d ms\n\z/)
  end

  it "styles a successful run on a terminal" do
    cwd = project_from("05-config/001-model-and-emit")

    actual = cli(["--color", "always"], cwd)

    actual.output.should eq(styled("[green]wrote[/] [link].baked/model.baked.json[/]\n", cwd))
    summary = Regex.escape(styled("[green bold]baked[/] 1 sheet into 1 file ", cwd))
    actual.errors.should match(/\A#{summary}\e\[90min \d+\.\d ms\e\[39m\n\z/)
  end

  it "says so when a run emits nothing" do
    cwd = project_with("define annotation {\n  entity { target: type }\n}\n")

    actual = cli([] of String, cwd)

    actual.errors.should match(/\Abaked 1 sheet into 0 files in \d+\.\d ms; only pages are emitted by default, and none were produced \(emit in config adds model, slots, trace\)\n\z/)
  end
end
