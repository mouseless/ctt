require "file_utils"
require "./spec_helper"

CLI_FIXTURES = Path[__DIR__].parent.parent / "specs"

record CliResult, code : Int32, output : String, errors : String

def cli(args : Array(String), cwd : Path) : CliResult
  output = IO::Memory.new
  errors = IO::Memory.new
  code = Bake::CLI.new(args, output, errors, cwd.to_s).run

  CliResult.new(code, output.to_s, errors.to_s)
end

def scratch_dir : Path
  dir = Path[File.tempname("bake-cli")]
  Dir.mkdir_p(dir)

  dir
end

def project_from(fixture : String) : Path
  project = scratch_dir / "project"
  FileUtils.cp_r((CLI_FIXTURES / fixture).to_s, project.to_s)

  project
end

def project_with(sheet : String) : Path
  project = scratch_dir
  File.write(project / "main.bake", sheet)

  project
end

describe Bake::CLI do
  it "answers --why from main.bake in the current folder" do
    cwd = CLI_FIXTURES / "05-config" / "001-model-and-emit"

    actual = cli(["--why", ":type"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("type Customer\n  entity\n    added  main.bake:11:3  :type\n")
  end

  it "reads the entry sheet it's given" do
    cwd = CLI_FIXTURES / "05-config"

    actual = cli(["001-model-and-emit/main.bake", "--why", ":type"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("type Customer\n  entity\n    added  001-model-and-emit/main.bake:11:3  :type\n")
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

    cli([] of String, cwd)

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

  it "says so when a run emits nothing" do
    cwd = project_with("define annotation {\n  entity { target: type }\n}\n")

    actual = cli([] of String, cwd)

    actual.errors.should match(/\Abaked 1 sheet into 0 files in \d+\.\d ms; only pages are emitted by default, and none were produced \(emit in config adds model, slots, trace\)\n\z/)
  end
end
