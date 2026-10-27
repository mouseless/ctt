require "file_utils"
require "./spec_helper"

CLI_FIXTURES = Path[__DIR__].parent / "specs"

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

describe Bake::CLI do
  it "answers --why from the nearest Bakefile.yml" do
    cwd = CLI_FIXTURES / "01-bakefile" / "001-defaults"

    actual = cli(["--why", ":type"], cwd)

    actual.code.should eq(0)
    actual.output.should eq("type Customer\n  entity\n    added  sheets/base.bake:6:3  :type\n")
  end

  it "reports a mistyped setting with exit code 1" do
    cwd = CLI_FIXTURES / "01-bakefile" / "901-unknown-setting"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("Bakefile.yml: error: unknown setting 'rulez'; did you mean 'rules'?\n")
  end

  it "asks for rules when there is neither an argument nor a Bakefile.yml" do
    cwd = scratch_dir

    actual = cli([] of String, cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("No rules given; pass them or set 'rules' in Bakefile.yml\n")
  end

  it "treats an unknown --emit value as a usage error" do
    cwd = CLI_FIXTURES / "01-bakefile" / "001-defaults"

    actual = cli(["--emit", "modl"], cwd)

    actual.code.should eq(2)
    actual.errors.should start_with("--emit: error: unknown emit 'modl'; did you mean 'model'?\n")
  end

  it "writes emitted files under .baked where it runs" do
    cwd = scratch_dir
    FileUtils.cp_r((CLI_FIXTURES / "01-bakefile" / "001-defaults").to_s, (cwd / "project").to_s)

    actual = cli([] of String, cwd / "project")

    actual.output.should eq("wrote .baked/model.baked.json\n")
    File.exists?(cwd / "project" / ".baked" / "model.baked.json").should be_true
  end
end
