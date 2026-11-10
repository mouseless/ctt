require "../spec_helper"

describe "bake --agent" do
  pending "prints YAML with --agent" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")

    actual = cli(["--agent", "--dry"], cwd)

    actual.output.should eq("files: [obj/model.baked.json]\ndry: true\ndiagnostics: []\nanswers: []\n")
  end

  pending "takes BAKE_AGENT=1 for --agent" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")
    ENV["BAKE_AGENT"] = "1"

    actual = cli(["--dry"], cwd)

    actual.output.should start_with("files: [obj/model.baked.json]\n")
  ensure
    ENV.delete("BAKE_AGENT")
  end

  it "lets an explicit option win over --agent" do
    cwd = project_from("12-export/001-export-model")

    actual = cli(["--agent", "--format", "json", "--dry"], cwd)

    JSON.parse(actual.output)["dry"].should eq(JSON::Any.new(true))
  end

  pending "takes the AGENT variable an agent sets for --agent" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")
    ENV["AGENT"] = "claude-code"

    actual = cli(["--dry"], cwd)

    actual.output.should start_with("files: [obj/model.baked.json]\n")
  ensure
    ENV.delete("AGENT")
  end

  pending "detects an agent by its own variable" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")
    ENV["CLAUDECODE"] = "1"

    actual = cli(["--dry"], cwd)

    actual.output.should start_with("files: [obj/model.baked.json]\n")
  ensure
    ENV.delete("CLAUDECODE")
  end

  pending "detects no agent with BAKE_AGENT=0" do # TEMP: until its case migrates
    cwd = project_from("12-export/001-export-model")
    ENV["CLAUDECODE"] = "1"
    ENV["BAKE_AGENT"] = "0"

    actual = cli(["--dry"], cwd)

    actual.output.should eq("would write obj/model.baked.json\n")
  ensure
    ENV.delete("CLAUDECODE")
    ENV.delete("BAKE_AGENT")
  end
end
