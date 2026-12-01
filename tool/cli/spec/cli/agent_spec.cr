require "../spec_helper"

describe "cttt --agent" do
  it "prints YAML with --agent, defaults left out" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--agent", "--dry"], cwd)

    actual.output.should eq("files: [\".ctt/source.json\", \".ctt/target.json\"]\ndry: true\n")
  end

  it "leaves out an answer's defaults under an agent" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--agent", "inspect", "source", "parent"], cwd)

    actual.output.should contain("has: true")
    ["files:", "dry:", "diagnostics:", "id:", "misses:", "declared:", ": null"].each do |default|
      actual.output.should_not contain(default)
    end
  end

  it "keeps a value whole under an agent, an empty list too" do
    cwd = project_from("03-attribute/009-empty")

    actual = cli(["--agent", "inspect", "source", "*"], cwd)

    actual.output.should contain("value: []")
  end

  it "leaves out defaults in an agent's JSON too" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--agent", "--format", "json", "--dry"], cwd)

    JSON.parse(actual.output).as_h.keys.should eq(["files", "dry"])
  end

  it "prints a usage error's message alone under an agent" do
    actual = cli(["--agent", "help", "rule"], scratch_dir)

    actual.code.should eq(2)
    actual.errors.should eq(
      "help topic 'rule' is for people; agents read 'cttt help language', " \
      "and 'cttt help unbuilt' for what isn't built yet\n"
    )
  end

  it "prints the usage under a usage error for a person" do
    actual = cli(["help", "rules"], scratch_dir)

    actual.code.should eq(2)
    actual.errors.should contain("\nUsage: cttt")
  end

  it "takes CTT_AGENT=1 for --agent" do
    cwd = project_from("13-export/001-export-tree")
    ENV["CTT_AGENT"] = "1"

    actual = cli(["--dry"], cwd)

    actual.output.should start_with("files: [\".ctt/source.json\", \".ctt/target.json\"]\n")
  ensure
    ENV.delete("CTT_AGENT")
  end

  it "lets an explicit option win over --agent" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--agent", "--format", "json", "--dry"], cwd)

    JSON.parse(actual.output)["dry"].should eq(JSON::Any.new(true))
  end

  it "takes the AGENT variable an agent sets for --agent" do
    cwd = project_from("13-export/001-export-tree")
    ENV["AGENT"] = "claude-code"

    actual = cli(["--dry"], cwd)

    actual.output.should start_with("files: [\".ctt/source.json\", \".ctt/target.json\"]\n")
  ensure
    ENV.delete("AGENT")
  end

  it "detects an agent by its own variable" do
    cwd = project_from("13-export/001-export-tree")
    ENV["CLAUDECODE"] = "1"

    actual = cli(["--dry"], cwd)

    actual.output.should start_with("files: [\".ctt/source.json\", \".ctt/target.json\"]\n")
  ensure
    ENV.delete("CLAUDECODE")
  end

  it "runs as for a person with --human, even under an agent" do
    cwd = project_from("13-export/001-export-tree")
    ENV["CLAUDECODE"] = "1"

    actual = cli(["--human", "--dry"], cwd)

    actual.output.should eq("would write .ctt/source.json\nwould write .ctt/target.json\n")
  ensure
    ENV.delete("CLAUDECODE")
  end

  it "lets --human cancel --agent" do
    cwd = project_from("13-export/001-export-tree")

    actual = cli(["--agent", "--human", "--dry"], cwd)

    actual.output.should eq("would write .ctt/source.json\nwould write .ctt/target.json\n")
  end

  it "detects no agent with CTT_AGENT=0" do
    cwd = project_from("13-export/001-export-tree")
    ENV["CLAUDECODE"] = "1"
    ENV["CTT_AGENT"] = "0"

    actual = cli(["--dry"], cwd)

    actual.output.should eq("would write .ctt/source.json\nwould write .ctt/target.json\n")
  ensure
    ENV.delete("CLAUDECODE")
    ENV.delete("CTT_AGENT")
  end
end
