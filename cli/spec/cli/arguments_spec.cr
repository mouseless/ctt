require "../spec_helper"

describe "bake arguments" do
  pending "reads main.bake in the folder given as the entry" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")

    actual = cli([".", "run"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("wrote obj/model.baked.json\n")
  end

  pending "reads main.bake in a folder given by name" do # TEMP: until its case migrates
    cwd = CLI_FIXTURES / "12-export"

    actual = cli(["001-export-model", "inspect", "annotations", "type"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("type Customer\n+ entity\n    M±B+0000 +++ type -> 001-export-model/main.bake:13:3\n")
  end

  pending "reads a command's name as the command, even when a folder has it" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")
    Dir.mkdir(cwd / "run")
    File.write(cwd / "run" / "main.bake", "unknown-block\n")

    command = cli(["run"], cwd)
    folder = cli(["./run"], cwd)

    command.output.should eq("wrote obj/model.baked.json\n")
    folder.errors.should start_with("run/main.bake:1:1: error:")
  end

  it "asks for the entry sheet before the command" do
    cwd = project_from("12-export/001-export-model")

    actual = cli(["run", "main.bake"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("Put the entry sheet before the command: bake main.bake run\n")
  end

  it "asks for an entry sheet when there is no main.bake" do
    cwd = scratch_dir

    actual = cli([] of String, cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("No main.bake here; pass an entry sheet\n")
  end

  it "asks for a main.bake in the folder given as the entry" do
    cwd = scratch_dir
    Dir.mkdir(cwd / "sub")

    actual = cli(["sub"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("No main.bake in 'sub'\n")
  end

  it "takes one entry sheet" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["main.bake", "main.bake"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("Pass one entry sheet, not 2\n")
  end

  it "asks for an option's value" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["--format"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("Missing value for --format\n")
  end

  it "asks for an entry sheet that exists" do
    cwd = scratch_dir

    actual = cli(["nope.bake"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("No sheet 'nope.bake'\n")
  end

  {
    ["inspect", "annotations", "type", "--dry"] => "--dry",
    ["check", "--dry"]                          => "--dry",
    ["--skip-functions"]                        => "--skip-functions",
    ["check", "--misses"]                       => "--misses",
    ["--id"]                                    => "--id",
    ["run", "--limit", "5"]                     => "--limit",
  }.each do |args, option|
    it "rejects #{option} outside its command: #{args.join(" ")}" do
      cwd = CLI_FIXTURES / "12-export" / "001-export-model"

      actual = cli(args, cwd)

      actual.code.should eq(2)
      actual.errors.should start_with("Unknown option: #{option}\n")
    end
  end

  it "groups each command's own options in the help" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["--help"], cwd)

    actual.output.should match(/^run:\n +--dry /m)
    actual.output.should match(/^inspect:\n +--misses .*\n(?: .*\n)* +--id .*\n(?: .*\n)* +--limit N /m)
    actual.output.should match(/^check:\n +--skip-functions /m)
  end

  it "asks for a mode it knows" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["--mode", "prd"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--mode: unknown mode 'prd'; use development or production\n")
  end

  it "asks for a colour setting it knows" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["--color", "sometimes"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--color: unknown setting 'sometimes'; use auto, always or never\n")
  end

  it "keeps every line of the help within 80 columns" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["--help"], cwd)

    actual.output.lines.reject { |line| line.size <= 80 }.should eq([] of String)
  end

  it "lists the environment variables bake reads at the end of the help" do
    cwd = CLI_FIXTURES / "12-export" / "001-export-model"

    actual = cli(["--help"], cwd)

    environment = actual.output.split("\nEnvironment:\n").last
    {"BAKE_LIB", "BAKE_HYPERLINK", "BAKE_AGENT", "AGENT", "CLAUDECODE", "BAKE_GUEST", "NO_COLOR"}.each do |name|
      environment.should contain(name)
    end
  end
end
