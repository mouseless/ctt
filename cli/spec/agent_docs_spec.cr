require "./spec_helper"

# Every ```bake block of an agent doc is real: a file's blocks, joined in order,
# make one entry sheet, and it bakes without an error or a warning. The blocks
# name `./source.schema.json`, `./source.json` and `./rules/*`; the project gives
# them the sample's schema, the tree below and an empty folder.
AGENT_DOCS = Path[__DIR__].parent.parent / "docs" / "agents"

AGENT_DOCS_SCHEMA = Path[__DIR__].parent.parent / "sample" / "source.schema.json"

AGENT_DOCS_TREE = <<-JSON
  {
    "types": [
      { "id": "Order", "properties": [{ "id": "Id" }, { "id": "Total" }], "methods": [{ "id": "Delete" }, { "id": "Cancel" }] },
      { "id": "Customer", "methods": [{ "id": "Delete" }] }
    ]
  }
  JSON

BAKE_BLOCK = /^```bake\n(.*?)^```$/m

describe "agent docs" do
  # The human examples.md shows the agents' sheets too: its first two `css`
  # blocks are the agents' `bake` blocks, so the run above checks them both.
  it "keeps the human examples' sheets the agents' own" do
    sheets = ->(path : Path, fence : String) { File.read(path).scan(/^```#{fence}\n(.*?)^```$/m).map(&.[1]) }

    human = sheets.call(AGENT_DOCS.parent / "examples.md", "css")
    sheets.call(AGENT_DOCS / "examples.md", "bake").should eq(human.first(2))
  end

  Dir.glob((AGENT_DOCS / "*.md").to_s).sort.each do |doc|
    blocks = File.read(doc).scan(BAKE_BLOCK).map(&.[1])
    next if blocks.empty?

    it "bakes the examples of #{Path[doc].basename}" do
      project = scratch_dir
      File.write(project / "main.bake", blocks.join("\n"))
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
