require "../spec_helper"

describe "cttt function options" do
  {
    ["--functions", "node fns.js"] => "--functions",
    ["--guest"]                    => "--guest",
    ["--timeout", "1000"]          => "--timeout",
    ["check", "--skip-functions"]  => "--skip-functions",
  }.each do |args, option|
    it "says #{option} is not supported yet" do
      cwd = project_from("12-export/001-export-tree")

      actual = cli(args, cwd)

      actual.code.should eq(1)
      actual.errors.should eq("error: '#{option}' is not supported yet\n")
      File.exists?(cwd / ".ctt").should be_false
    end
  end

  it "says CTT_GUEST is not supported yet" do
    cwd = project_from("12-export/001-export-tree")
    ENV["CTT_GUEST"] = "1"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("error: 'CTT_GUEST' is not supported yet\n")
  ensure
    ENV.delete("CTT_GUEST")
  end
end
