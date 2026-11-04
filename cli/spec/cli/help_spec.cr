require "../spec_helper"

DOCS = Path[__DIR__].parent.parent.parent / "docs"

describe "bake help" do
  it "prints a topic's doc" do
    actual = cli(["help", "selectors"], scratch_dir)

    actual.code.should eq(0)
    actual.output.should start_with("# Selectors\n")
  end

  it "turns a link to another doc into the command printing it" do
    actual = cli(["help", "sheets"], scratch_dir)

    actual.output.should contain("in a later tier (Order, `bake help order`)")
    actual.output.should_not contain("(order.md)")
  end

  it "names the command alone when a link's text is a file name" do
    actual = cli(["help", "sheets"], scratch_dir)

    actual.output.should contain("see `bake help cli`")
  end

  it "keeps only the text of a link to a doc bake doesn't carry" do
    actual = cli(["help", "language"], scratch_dir)

    actual.output.should contain("The syntax is bake.ebnf, in W3C EBNF")
  end

  it "prints the agent version under an agent" do
    actual = cli(["--agent", "help", "language"], scratch_dir)

    actual.output.should start_with("# Language\n")
  end

  it "prints the human version otherwise" do
    actual = cli(["help", "language"], scratch_dir)

    actual.output.should start_with("# Baked Rule Sheets")
  end

  it "prints a topic with no agent version to an agent too" do
    actual = cli(["--agent", "help", "selectors"], scratch_dir)

    actual.output.should start_with("# Selectors\n")
  end

  it "lists the topics without one" do
    actual = cli(["help"], scratch_dir)

    actual.code.should eq(0)
    actual.output.should contain("selectors")
    actual.output.should contain("Selectors")
  end

  it "tells an agent what to read first, when needed and never" do
    actual = cli(["--agent", "help"], scratch_dir)

    actual.output.should match(/^\| first +\| `bake help language` +\|/m)
    actual.output.should match(/^\| never, for now +\| `bake help examples` +\|/m)
    actual.output.should_not contain("people: the same, as text")
    actual.output.should_not contain("bake.ebnf")
  end

  it "refuses an unknown topic, naming a close one" do
    actual = cli(["help", "selector"], scratch_dir)

    actual.code.should eq(2)
    actual.errors.should start_with("unknown help topic 'selector'; did you mean 'selectors'?\n")
  end

  it "refuses more than one topic" do
    actual = cli(["help", "order", "model"], scratch_dir)

    actual.code.should eq(2)
    actual.errors.should start_with("help takes one topic, not 2\n")
  end

  it "carries every doc a topic stands for" do
    files = Dir.glob((DOCS / "language" / "*.md").to_s, (DOCS / "agents" / "*.md").to_s) +
            ["cli.md", "inspect.md", "examples.md"].map { |name| (DOCS / name).to_s }
    carried = Bake::Help::TOPICS.flat_map { |topic| [topic.human, topic.agent].compact.map { |doc| (DOCS / doc.path).to_s } }

    files.sort.should eq(carried.sort)
  end
end
