require "../spec_helper"

describe "bake run" do
  pending "runs with the run command, as with none" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["run"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("wrote obj/model.baked.json\n")
  end

  pending "runs the entry sheet given before the command" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["main.bake", "run"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("wrote obj/model.baked.json\n")
  end

  pending "writes nothing with --dry, saying what it would write" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["run", "--dry"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("would write obj/model.baked.json\n")
    File.exists?(cwd / "obj").should be_false
  end

  pending "fails with --dry as without it" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "15-config" / "901-unknown-setting"

    actual = cli(["run", "--dry"], cwd)

    actual.code.should eq(1)
    actual.output.should eq("")
    actual.errors.should eq("main.bake:2:3: error: unknown setting 'ordr'; did you mean 'order'?\n")
  end

  pending "fails on a warning with --dry and --mode prod" do # TEMP: until its case migrates
    cwd = project_from("13-layer/008-missing-index-entry")

    actual = cli(["run", "--dry", "--mode", "prod"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:8:20: error: no layer 'compliance'; 'audit' goes last\n")
  end

  it "says dry in the JSON document" do
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["--format", "json", "--dry"], cwd)

    JSON.parse(actual.output)["dry"].should eq(JSON::Any.new(true))
    File.exists?(cwd / "obj").should be_false
  end

  it "writes each export to its path in out-dir, .baked next to the entry sheet, from any sheet" do
    cwd = project_from("12-export/001-export-tree")

    actual = cli([] of String, cwd)

    actual.output.should eq("wrote .baked/source.json\n")
    File.exists?(cwd / ".baked" / "source.json").should be_true
  end

  it "writes into the out-dir @config sets, relative to its sheet" do
    cwd = project_from("12-export/001-export-tree")
    File.write(cwd / "sheets" / "exports.bake", "@config { out-dir: \"../out\"; }\n\n@export source tree \"source.json\";\n")

    actual = cli([] of String, cwd)

    actual.output.should eq("wrote out/source.json\n")
    File.exists?(cwd / "out" / "source.json").should be_true
  end

  it "writes a file two exports name once" do
    cwd = project_from("12-export/001-export-tree")
    File.write(cwd / "main.bake", File.read(cwd / "main.bake") + "\n@export source tree \"source.json\";\n")

    actual = cli([] of String, cwd)

    actual.output.should eq("wrote .baked/source.json\n")
  end

  # TEMP: until its case migrates
  pending "creates files the group can write, so people sharing a project can rerun it" do
    cwd = project_from("12-export/001-export-tree")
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

  it "reports a file it can't write at its export, instead of crashing" do
    cwd = project_from("12-export/001-export-tree")
    Dir.mkdir(cwd / ".baked")
    File.chmod(cwd / ".baked", 0o555)

    actual = cli([] of String, cwd)

    File.chmod(cwd / ".baked", 0o755)
    actual.code.should eq(1)
    actual.errors.should eq(
      "sheets/exports.bake:1:21: error: can't write '.baked/source.json': Permission denied [write-failed]\n"
    )
  end

  pending "summarizes a run on stderr" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-tree")

    actual = cli([] of String, cwd)

    actual.errors.should match(/\Abaked 1 sheet into 1 file in \d+\.\d ms\n\z/)
  end

  pending "prints each stage's time with --timings" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["--timings"], cwd)

    actual.errors.lines.first.should match(/\Aparse \d+\.\d ms, prepare \d+\.\d ms, run \d+\.\d ms, write \d+\.\d ms\z/)
  end

  pending "styles a successful run on a terminal" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["--color", "always"], cwd)

    actual.output.should eq(styled("[green]wrote[/] [link]obj/model.baked.json[/]\n", cwd))
    summary = Regex.escape(styled("[green bold]baked[/] 1 sheet into 1 file ", cwd))
    actual.errors.should match(/\A#{summary}\e\[90min \d+\.\d ms\e\[39m\n\z/)
  end

  pending "says so when a run exports nothing" do # TEMP: until its case migrates
    cwd = project_with("define annotation {\n  entity { target: type; }\n}\n")

    actual = cli([] of String, cwd)

    nothing = Regex.escape("; nothing exported (export adds tree, pages, locale)")
    actual.errors.should match(/\Abaked 1 sheet into 0 files in \d+\.\d ms#{nothing}\n\z/)
  end
end
