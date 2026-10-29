require "./spec_helper"

describe Bake::CLI do
  pending "answers --why from main.bake in the current folder" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["--why", ":type"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("why -> type Customer\n  entity\n    BBA+0000 +++ :type -> main.bake:13:3\n")
  end

  pending "reads the entry sheet it's given" do
    cwd = CLI_FIXTURES / "09-export"

    actual = cli(["001-export-model/main.bake", "--why", ":type"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("why -> type Customer\n  entity\n    BBA+0000 +++ :type -> 001-export-model/main.bake:13:3\n")
  end

  it "reports a mistyped setting with exit code 1" do
    cwd = CLI_FIXTURES / "05-config" / "901-unknown-setting"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:2:3: error: unknown setting 'ordr'; did you mean 'order'?\n")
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

  pending "fails on a warning with --mode prod" do
    cwd = project_from("07-orders/008-unknown-neighbour")

    actual = cli(["--mode", "prod"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:6:20: error: no layer 'compliance'; 'audit' goes last\n")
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
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["--why-not", ":type"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--why-not: name what it should have got, as in --why-not ':method#approve' dangerous, or pass --show-every-miss\n")
  end

  it "asks for a mode it knows" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["--mode", "prd"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--mode: unknown mode 'prd'; use dev or prod\n")
  end

  it "asks for a colour setting it knows" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["--color", "sometimes"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--color: unknown setting 'sometimes'; use auto, always or never\n")
  end

  pending "reports an unknown export with exit code 1" do
    cwd = CLI_FIXTURES / "09-export" / "901-unknown-export"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:2:3: error: unknown export 'modl'; did you mean 'model'?\n")
  end

  pending "writes each export to its path, relative to the entry sheet" do
    cwd = project_from("09-export/001-export-model")

    actual = cli([] of String, cwd)

    actual.output.should eq("wrote obj/model.baked.json\n")
    File.exists?(cwd / "obj" / "model.baked.json").should be_true
  end

  pending "creates files the group can write, so people sharing a project can rerun it" do
    cwd = project_from("09-export/001-export-model")
    # Bake asks for 0o666 and the umask decides; a shared setup uses 002, while
    # CI runners default to 022.
    umask = LibC.umask(0o002)

    begin
      cli([] of String, cwd)
    ensure
      LibC.umask(umask)
    end

    actual = File.info(cwd / "obj" / "model.baked.json").permissions
    actual.includes?(File::Permissions::GroupWrite).should be_true
  end

  pending "reports a file it can't write instead of crashing" do
    cwd = project_from("09-export/001-export-model")
    Dir.mkdir(cwd / "obj")
    File.chmod(cwd / "obj", 0o555)

    actual = cli([] of String, cwd)

    File.chmod(cwd / "obj", 0o755)
    actual.code.should eq(1)
    actual.errors.should eq("obj/model.baked.json: error: can't write the file: Permission denied\n")
  end

  pending "summarizes a run on stderr" do
    cwd = project_from("09-export/001-export-model")

    actual = cli([] of String, cwd)

    actual.errors.should match(/\Abaked 1 sheet into 1 file in \d+\.\d ms\n\z/)
  end

  pending "styles a successful run on a terminal" do
    cwd = project_from("09-export/001-export-model")

    actual = cli(["--color", "always"], cwd)

    actual.output.should eq(styled("[green]wrote[/] [link]obj/model.baked.json[/]\n", cwd))
    summary = Regex.escape(styled("[green bold]baked[/] 1 sheet into 1 file ", cwd))
    actual.errors.should match(/\A#{summary}\e\[90min \d+\.\d ms\e\[39m\n\z/)
  end

  pending "says so when a run exports nothing" do
    cwd = project_with("define annotation {\n  entity { target: type }\n}\n")

    actual = cli([] of String, cwd)

    actual.errors.should match(/\Abaked 1 sheet into 0 files in \d+\.\d ms; nothing exported \(export adds model, pages, locale\)\n\z/)
  end
end
