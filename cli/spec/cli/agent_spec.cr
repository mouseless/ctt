require "../spec_helper"

describe "bake --agent" do
  it "prints YAML with --agent" do
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["--agent", "--dry"], cwd)

    actual.output.should eq("files: [\".baked/source.json\"]\ndry: true\ndiagnostics: []\nanswers: []\n")
  end

  it "takes BAKE_AGENT=1 for --agent" do
    cwd = project_from("12-export/001-export-tree")
    ENV["BAKE_AGENT"] = "1"

    actual = cli(["--dry"], cwd)

    actual.output.should start_with("files: [\".baked/source.json\"]\n")
  ensure
    ENV.delete("BAKE_AGENT")
  end

  it "lets an explicit option win over --agent" do
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["--agent", "--format", "json", "--dry"], cwd)

    JSON.parse(actual.output)["dry"].should eq(JSON::Any.new(true))
  end

  it "takes the AGENT variable an agent sets for --agent" do
    cwd = project_from("12-export/001-export-tree")
    ENV["AGENT"] = "claude-code"

    actual = cli(["--dry"], cwd)

    actual.output.should start_with("files: [\".baked/source.json\"]\n")
  ensure
    ENV.delete("AGENT")
  end

  it "detects an agent by its own variable" do
    cwd = project_from("12-export/001-export-tree")
    ENV["CLAUDECODE"] = "1"

    actual = cli(["--dry"], cwd)

    actual.output.should start_with("files: [\".baked/source.json\"]\n")
  ensure
    ENV.delete("CLAUDECODE")
  end

  it "runs as for a person with --human, even under an agent" do
    cwd = project_from("12-export/001-export-tree")
    ENV["CLAUDECODE"] = "1"

    actual = cli(["--human", "--dry"], cwd)

    actual.output.should eq("would write .baked/source.json\n")
  ensure
    ENV.delete("CLAUDECODE")
  end

  it "lets --human cancel --agent" do
    cwd = project_from("12-export/001-export-tree")

    actual = cli(["--agent", "--human", "--dry"], cwd)

    actual.output.should eq("would write .baked/source.json\n")
  end

  it "detects no agent with BAKE_AGENT=0" do
    cwd = project_from("12-export/001-export-tree")
    ENV["CLAUDECODE"] = "1"
    ENV["BAKE_AGENT"] = "0"

    actual = cli(["--dry"], cwd)

    actual.output.should eq("would write .baked/source.json\n")
  ensure
    ENV.delete("CLAUDECODE")
    ENV.delete("BAKE_AGENT")
  end
end
