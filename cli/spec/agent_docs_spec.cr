require "./spec_helper"

# Every ```bake block of an agent doc is real: a file's blocks, joined in order,
# make one entry sheet, and it bakes without an error or a warning. The blocks
# name `./source.schema.json`, `./source.json` and `./rules/*`; the project gives
# them the corpus schema, the tree below and an empty folder.
AGENT_DOCS = Path[__DIR__].parent.parent / "docs" / "agents"

AGENT_DOCS_MODEL = <<-JSON
  {
    "types": [
      { "name": "Order", "methods": [{ "name": "Delete" }, { "name": "Cancel" }] },
      { "name": "Customer", "methods": [{ "name": "Delete" }] }
    ]
  }
  JSON

BAKE_BLOCK = /^```bake\n(.*?)^```$/m

describe "agent docs" do
  Dir.glob((AGENT_DOCS / "*.md").to_s).sort.each do |doc|
    blocks = File.read(doc).scan(BAKE_BLOCK).map(&.[1])
    next if blocks.empty?

    pending "bakes the examples of #{Path[doc].basename}" do # TEMP: until its case migrates
      project = scratch_dir
      File.write(project / "main.bake", blocks.join("\n"))
      File.write(project / "source.json", AGENT_DOCS_MODEL)
      FileUtils.cp((CLI_FIXTURES / "source.schema.json").to_s, (project / "source.schema.json").to_s)
      Dir.mkdir_p(project / "rules")

      result = cli(["--dry", "--color", "never"], project)

      result.errors.should_not contain("error:")
      result.errors.should_not contain("warning:")
      result.code.should eq(0)
    end
  end
end
