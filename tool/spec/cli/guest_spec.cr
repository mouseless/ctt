require "../spec_helper"

describe "cttt guest mode" do
  it "says --guest is not supported yet" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--guest"], cwd)

    actual.code.should eq(1)
    actual.errors.should eq("error: '--guest' is not supported yet\n")
    File.exists?(cwd / ".ctt").should be_false
  end

  it "says CTT_GUEST is not supported yet" do
    cwd = project_from("13-export/001-export-tree")
    ENV["CTT_GUEST"] = "1"

    actual = cli([] of String, cwd)

    actual.code.should eq(1)
    actual.errors.should eq("error: 'CTT_GUEST' is not supported yet\n")
  ensure
    ENV.delete("CTT_GUEST")
  end
end
