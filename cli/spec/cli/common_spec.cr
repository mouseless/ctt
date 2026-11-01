require "../spec_helper"

describe "bake, any command" do
  it "reads main.bake in the folder given as the entry" do
    cwd = project_from("09-export/001-export-model")

    actual = cli([".", "run"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("wrote obj/model.baked.json\n")
  end

  it "reads main.bake in a folder given by name" do
    cwd = CLI_FIXTURES / "09-export"

    actual = cli(["001-export-model", "inspect", ":type", "--why"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("why -> type Customer\n  entity\n    M±B+0000 +++ :type -> 001-export-model/main.bake:13:3\n")
  end

  it "reads a command's name as the command, even when a folder has it" do
    cwd = project_from("09-export/001-export-model")
    Dir.mkdir(cwd / "run")
    File.write(cwd / "run" / "main.bake", "unknown-block\n")

    command = cli(["run"], cwd)
    folder = cli(["./run"], cwd)

    command.output.should eq("wrote obj/model.baked.json\n")
    folder.errors.should start_with("run/main.bake:1:1: error:")
  end

  it "asks for the entry sheet before the command" do
    cwd = project_from("09-export/001-export-model")

    actual = cli(["run", "main.bake"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("Put the entry sheet before the command: bake main.bake run\n")
  end

  {
    ["--functions", "node fns.js"] => "--functions",
    ["--guest"]                    => "--guest",
    ["--timeout", "1000"]          => "--timeout",
    ["check", "--skip-functions"]  => "--skip-functions",
  }.each do |args, option|
    it "says #{option} is not supported yet" do
      cwd = project_from("09-export/001-export-model")

      actual = cli(args, cwd)

      actual.code.should eq(1)
      actual.errors.should eq("error: '#{option}' is not supported yet\n")
      File.exists?(cwd / "obj").should be_false
    end
  end

  it "says BAKE_GUEST is not supported yet" do
    cwd = project_from("09-export/001-export-model")
    ENV["BAKE_GUEST"] = "1"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("error: 'BAKE_GUEST' is not supported yet\n")
  ensure
    ENV.delete("BAKE_GUEST")
  end

  it "prints one JSON document with --format json" do
    cwd = project_from("09-export/001-export-model")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    JSON.parse(actual.output).should eq(JSON.parse(%({"files": ["obj/model.baked.json"], "dry": false, "diagnostics": [], "answers": []})))
    actual.errors.should eq("")
    File.exists?(cwd / "obj" / "model.baked.json").should be_true
  end

  it "prints the document as YAML with --format yaml, short lists inline" do
    cwd = project_from("09-export/001-export-model")

    actual = cli(["--format", "yaml", "--dry"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("files: [obj/model.baked.json]\ndry: true\ndiagnostics: []\nanswers: []\n")
  end

  {
    {"10-output/001-model-values", ["inspect", ":type", "--why", "--why-not"]},
    {"10-output/004-annotation-notes", ["inspect", ":method#delete", "dangerous", "--why", "--why-not"]},
    {"08-model/007-dotted-names", ["inspect", "Order\\.Line", "--id", "--why"]},
    {"07-orders/008-unknown-neighbour", [] of String},
  }.each do |fixture, args|
    it "writes YAML holding exactly the JSON's data: #{fixture} #{args.join(" ")}" do
      cwd = project_from(fixture)
      args += ["--dry"] if args.empty?

      json = cli(args + ["--format", "json"], cwd).output
      yaml = cli(args + ["--format", "yaml"], cwd).output

      JSON.parse(YAML.parse(yaml).to_json).should eq(JSON.parse(json))
    end
  end

  it "takes yml for yaml" do
    cwd = project_from("09-export/001-export-model")

    actual = cli(["--format", "yml", "--dry"], cwd)

    actual.output.should eq(cli(["--format", "yaml", "--dry"], cwd).output)
  end

  it "asks for a format it knows" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["--format", "xml"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--format: unknown format 'xml'; use text, json or yaml\n")
  end

  it "puts warnings in the JSON document" do
    cwd = project_from("07-orders/008-unknown-neighbour")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(0)
    JSON.parse(actual.output)["diagnostics"].as_a.map(&.["severity"]).should eq(["warning"])
    actual.errors.should eq("")
  end

  it "puts an error in the JSON document, with exit code 1" do
    cwd = project_from("01-annotations/903-missing-property")

    actual = cli(["--format", "json"], cwd)

    actual.code.should eq(1)
    document = JSON.parse(actual.output)
    document["diagnostics"][0]["severity"].should eq("error")
    document["diagnostics"][0]["hint"].as_s.should start_with("bake ")
    document["files"].should eq(JSON.parse("[]"))
    actual.errors.should eq("")
  end

  it "reports a mistyped setting with exit code 1" do
    cwd = CLI_FIXTURES / "05-config" / "901-unknown-setting"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("main.bake:2:3: error: unknown setting 'ordr'; did you mean 'order'?\n")
  end

  it "imports a bare path from a --lib folder" do
    cwd = project_with(%(import "acme/theme";\nannotations {\n  :type { add: entity; }\n}\n))
    search = scratch_dir
    Dir.mkdir_p(search / "acme")
    File.write(search / "acme" / "theme.bake", "define annotation {\n  entity { target: type; }\n}\n")
    File.write(search / "acme" / "model.schema.json", File.read(CLI_FIXTURES / "model.schema.json"))
    File.write(cwd / "main.bake", %(define metamodel { src: "acme/model.schema.json"; }\n) + File.read(cwd / "main.bake"))

    actual = cli(["--lib", search.to_s], cwd)

    actual.code.should eq(0)
  end

  it "searches BAKE_LIB after --lib" do
    cwd = project_with(%(import "acme/theme";\n))
    first, second = scratch_dir, scratch_dir
    Dir.mkdir_p(second / "acme")
    File.write(second / "acme" / "theme.bake", "unknown-block\n")
    ENV["BAKE_LIB"] = [first, second].join(Process::PATH_DELIMITER)

    actual = cli([] of String, cwd)

    actual.errors.should start_with("#{Path[second / "acme" / "theme.bake"].relative_to(cwd)}:1:1: error:")
  ensure
    ENV.delete("BAKE_LIB")
  end

  it "reads an absolute src path as is" do
    schema = (CLI_FIXTURES / "model.schema.json").expand
    cwd = project_with(%(define metamodel { src: "#{schema}"; }\nannotations {\n  :type { }\n}\n))

    actual = cli([] of String, cwd)

    actual.code.should eq(0)
  end

  it "hints where to add a search path when a bare import finds nothing" do
    cwd = project_with(%(import "acme/theme";\n))

    actual = cli([] of String, cwd)

    actual.errors.should eq("main.bake:1:8: error: no sheet 'acme/theme' in the search paths\nhint: add a search path with --lib or BAKE_LIB\n")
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
    actual.errors.should eq("main.bake:8:20: error: no layer 'compliance'; 'audit' goes last\n")
  end

  it "links locations in the format BAKE_HYPERLINK gives" do
    cwd = CLI_FIXTURES / "05-config" / "901-unknown-setting"
    ENV["BAKE_HYPERLINK"] = "vscode://file{path}:{line}:{column}"

    actual = cli(["--color", "always"], cwd)

    actual.errors.should start_with("\e]8;;vscode://file#{cwd / "main.bake"}:2:3\e\\")
  ensure
    ENV.delete("BAKE_HYPERLINK")
  end

  {
    ["inspect", ":type", "--why", "--dry"] => "--dry",
    ["check", "--dry"]                     => "--dry",
    ["--skip-functions"]                   => "--skip-functions",
    ["check", "--why-not"]                 => "--why-not",
    ["--id"]                               => "--id",
  }.each do |args, option|
    it "rejects #{option} outside its command: #{args.join(" ")}" do
      cwd = CLI_FIXTURES / "09-export" / "001-export-model"

      actual = cli(args, cwd)

      actual.code.should eq(2)
      actual.errors.should start_with("Unknown option: #{option}\n")
    end
  end

  it "groups each command's own options in the help" do
    cwd = CLI_FIXTURES / "09-export" / "001-export-model"

    actual = cli(["--help"], cwd)

    actual.output.should match(/^run:\n +--dry /m)
    actual.output.should match(/^inspect:\n +--why .*\n +--why-not /m)
    actual.output.should match(/^check:\n +--skip-functions /m)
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
end
