require "../spec_helper"

describe "bake function options" do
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
      File.exists?(cwd / ".baked").should be_false
    end
  end

  it "says BAKE_GUEST is not supported yet" do
    cwd = project_from("12-export/001-export-tree")
    ENV["BAKE_GUEST"] = "1"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("error: 'BAKE_GUEST' is not supported yet\n")
  ensure
    ENV.delete("BAKE_GUEST")
  end
end
