require "../spec_helper"

DOCS = Path[__DIR__].parent.parent.parent / "docs"

describe "bake help" do
  it "prints a topic's doc" do
    actual = cli(["help", "rule"], scratch_dir)

    actual.code.should eq(0)
    actual.output.should start_with("# Rule\n")
  end

  it "prints the agent version under an agent" do
    actual = cli(["--agent", "help", "language"], scratch_dir)

    actual.output.should start_with("# Language\n")
  end

  it "prints the human version otherwise" do
    actual = cli(["help", "language"], scratch_dir)

    actual.output.should start_with("# Language Specification\n")
  end

  it "prints the human version with --human under an agent" do
    actual = cli(["--agent", "--human", "help", "language"], scratch_dir)

    actual.output.should start_with("# Language Specification\n")
  end

  it "prints a topic with no agent version to an agent too" do
    actual = cli(["--agent", "help", "rule"], scratch_dir)

    actual.output.should start_with("# Rule\n")
  end

  it "lists the topics without one" do
    actual = cli(["help"], scratch_dir)

    actual.code.should eq(0)
    actual.output.should contain("attribute")
    actual.output.should contain("Attribute")
  end

  it "tells an agent what to read first, when needed and never" do
    actual = cli(["--agent", "help"], scratch_dir)

    actual.output.should match(/^\| first +\| 'bake help language' +\|/m)
    actual.output.should match(/^\| never, for now +\| 'bake help examples' +\|/m)
    actual.output.should_not contain("people: the same, as text")
    actual.output.should_not contain("bake.ebnf.md")
  end

  it "refuses an unknown topic, naming a close one" do
    actual = cli(["help", "rules"], scratch_dir)

    actual.code.should eq(2)
    actual.errors.should start_with("unknown help topic 'rules'; did you mean 'rule'?\n")
  end

  it "refuses more than one topic" do
    actual = cli(["help", "order", "model"], scratch_dir)

    actual.code.should eq(2)
    actual.errors.should start_with("help takes one topic, not 2\n")
  end

  it "carries every doc a topic stands for" do
    files = Dir.glob((DOCS / "language" / "*.md").to_s, (DOCS / "agents" / "*.md").to_s) +
            ["cli.md", "inspect.md", "examples.md"].map { |name| (DOCS / name).to_s }
    carried = Bake::Help::TOPICS.flat_map do |topic|
      [topic.human, topic.agent].compact.map { |doc| (DOCS / doc.path).to_s }
    end

    files.sort.should eq(carried.sort)
  end
end
