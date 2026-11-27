require "./spec_helper"

REPO       = Path[__DIR__].parent.parent.parent
AGENT_DOCS = [REPO / "lang" / "agents", REPO / "docs" / "agents"]

AGENT_DOCS_SOURCE_SCHEMA = REPO / "lang" / "examples" / "domain.schema.json"
AGENT_DOCS_TARGET_SCHEMA = REPO / "lang" / "examples" / "pages.schema.json"

AGENT_DOCS_TREE = <<-JSON
  {
    "types": [
      {
        "id": "Order",
        "properties": [{ "id": "Id" }, { "id": "Total" }],
        "methods": [{ "id": "Delete" }, { "id": "Cancel" }]
      },
      { "id": "Customer", "methods": [{ "id": "Delete" }] }
    ]
  }
  JSON

CTTL_BLOCK = /^```cttl\n(.*?)^```$/m

describe "agent docs" do
  it "keeps the human examples' sheets the agents' own" do
    sheets = ->(path : Path, fence : String) { File.read(path).scan(/^```#{fence}\n(.*?)^```$/m).map(&.[1]) }

    human = sheets.call(REPO / "lang" / "examples" / "README.md", "css")
    sheets.call(REPO / "lang" / "agents" / "examples.md", "cttl").should eq(human.first(2))
  end

  Dir.glob(AGENT_DOCS.map { |dir| (dir / "*.md").to_posix.to_s }).sort.each do |doc|
    blocks = File.read(doc).scan(CTTL_BLOCK).map(&.[1])
    next if blocks.empty?

    it "runs the examples of #{Path[doc].basename}" do
      project = scratch_dir
      File.write(project / "main.ctts", blocks.join("\n"))
      File.write(project / "source.json", AGENT_DOCS_TREE)
      {"source.schema.json", "domain.schema.json"}.each do |name|
        FileUtils.cp(AGENT_DOCS_SOURCE_SCHEMA.to_s, (project / name).to_s)
      end
      {"target.schema.json", "pages.schema.json"}.each do |name|
        FileUtils.cp(AGENT_DOCS_TARGET_SCHEMA.to_s, (project / name).to_s)
      end
      Dir.mkdir_p(project / "rules")

      result = cli(["--dry", "--color", "never"], project)

      result.errors.should_not contain("error:")
      result.errors.should_not contain("warning:")
      result.code.should eq(0)
    end
  end
end
