require "./spec_helper"

# Every ```cttl block of an agent doc is real: a file's blocks, joined in order,
# make one entry sheet, and it runs without an error or a warning. The blocks
# name `./source.schema.json`, `./source.json` and `./rules/*`; the project gives
# them the examples' schema, the tree below and an empty folder.
REPO       = Path[__DIR__].parent.parent
AGENT_DOCS = [REPO / "lang" / "agents", REPO / "docs" / "agents"]

AGENT_DOCS_SCHEMA = REPO / "lang" / "examples" / "source.schema.json"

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
  # The human examples page shows the agents' sheets too: its first two `css`
  # blocks are the agents' `cttl` blocks, so the run above checks them both.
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
      FileUtils.cp(AGENT_DOCS_SCHEMA.to_s, (project / "source.schema.json").to_s)
      Dir.mkdir_p(project / "rules")

      result = cli(["--dry", "--color", "never"], project)

      result.errors.should_not contain("error:")
      result.errors.should_not contain("warning:")
      result.code.should eq(0)
    end
  end
end
