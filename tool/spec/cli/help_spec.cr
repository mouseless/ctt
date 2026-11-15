require "../spec_helper"

DOCS = Path[__DIR__].parent.parent.parent / "docs"

describe "cttt help" do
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

  it "colours a doc with --color always" do
    actual = cli(["--color", "always", "help", "rule"], scratch_dir)

    actual.output.should start_with(styled("[light-blue bold]# Rule[/]\n", scratch_dir))
  end

  it "prints a doc plain with --color never" do
    actual = cli(["--color", "never", "help", "rule"], scratch_dir)

    actual.output.should_not contain("\e[")
  end

  it "prints the agent's doc plain, even with --color always" do
    actual = cli(["--agent", "--color", "always", "help", "language"], scratch_dir)

    actual.output.should_not contain("\e[")
  end

  it "refuses a person's topic under an agent, pointing at language and unbuilt" do
    actual = cli(["--agent", "help", "rule"], scratch_dir)

    actual.code.should eq(2)
    actual.errors.should start_with(
      "help topic 'rule' is for people; agents read 'cttt help language', " \
      "and 'cttt help unbuilt' for what isn't built yet\n"
    )
  end

  it "prints a person's topic under an agent with --human" do
    actual = cli(["--agent", "--human", "help", "rule"], scratch_dir)

    actual.output.should start_with("# Rule\n")
  end

  it "prints what isn't built yet to an agent" do
    actual = cli(["--agent", "help", "unbuilt"], scratch_dir)

    actual.output.should start_with("# Unbuilt\n")
  end

  it "suggests only a topic the reader can open" do
    actual = cli(["help", "unbuil"], scratch_dir)

    actual.code.should eq(2)
    actual.errors.should_not contain("unbuilt")
  end

  it "knows no unbuilt topic for a person" do
    actual = cli(["help", "unbuilt"], scratch_dir)

    actual.code.should eq(2)
    actual.errors.should start_with("unknown help topic 'unbuilt'")
  end

  it "lists the topics without one" do
    actual = cli(["help"], scratch_dir)

    actual.code.should eq(0)
    actual.output.should contain("attribute")
    actual.output.should contain("Attribute")
  end

  it "tells an agent what to read first, when needed and never" do
    actual = cli(["--agent", "help"], scratch_dir)

    actual.output.should match(/^\| first +\| 'cttt help language' +\|/m)
    actual.output.should match(/^\| when needed +\| 'cttt help unbuilt' +\|/m)
    actual.output.should match(/^\| when needed +\| 'cttt help examples' +\|/m)
    actual.output.should_not contain("people: the same, as text")
    actual.output.should_not contain("cttl.ebnf.md")
  end

  it "prints the sections holding every word of --search, each under its topic" do
    actual = cli(["help", "--search", "unquoted text"], scratch_dir)

    actual.code.should eq(0)
    actual.output.should contain("## errors: `unquoted-text` ('cttt help errors')\n")
    actual.output.should contain("## selector: Subtype selectors ('cttt help selector')\n")
  end

  it "searches only the docs an agent opens" do
    actual = cli(["--agent", "help", "--search", "unquoted text"], scratch_dir)

    actual.code.should eq(0)
    actual.output.should contain("('cttt help language')")
    actual.output.should_not contain("('cttt help errors')")
  end

  it "searches the one topic given" do
    actual = cli(["help", "selector", "--search", "unquoted text"], scratch_dir)

    actual.output.scan(/^## (\w[\w-]*):/m).map(&.[1]).uniq.should eq(["selector"])
  end

  it "lists only the headings when the sections found run past 3,000 characters" do
    actual = cli(["--agent", "help", "--search", "custom property"], scratch_dir)

    actual.code.should eq(0)
    first, *rest = actual.output.lines
    first.should match(/\A\d+ sections hold 'custom property'; add a word, or open one:\z/)
    rest.should_not be_empty
    rest.each(&.should(start_with("## ")))
  end

  it "prints one section whole, however long" do
    actual = cli(["help", "selector", "--search", "unquoted text"], scratch_dir)

    actual.output.should start_with("## selector: Subtype selectors ('cttt help selector')\n")
    actual.output.should contain("Text is always quoted")
  end

  it "says when no section holds the words" do
    actual = cli(["help", "--search", "zzqx nothing"], scratch_dir)

    actual.code.should eq(1)
    actual.errors.should eq("no help section holds 'zzqx nothing'\n")
  end

  it "never reads a heading inside code as a section" do
    actual = cli(["--agent", "help", "inspect", "--search", "Customer.Delete"], scratch_dir)

    actual.output.should contain("## inspect: Answer ('cttt help inspect')")
    actual.output.should_not contain("## inspect: cttt inspect source")
  end

  it "keeps a row's continuation in the agents' table, with its row" do
    actual = cli(["--agent", "help"], scratch_dir)

    actual.output.should contain("built, one full with the rest")
    actual.output.should_not contain("using it")
  end

  it "lists only the topics an agent opens, each titled from its agents' doc" do
    actual = cli(["--agent", "help"], scratch_dir)

    actual.output.should contain("\n  language  Language\n")
    actual.output.should contain("\n  unbuilt   Unbuilt\n")
    actual.output.should_not contain("\n  sheet ")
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
    lang = DOCS.parent / "lang"
    # Paths compare with `/`, as a glob takes and gives them on Windows too.
    patterns = [lang / "*.md", lang / "agents" / "*.md", DOCS / "agents" / "*.md"].map(&.to_posix.to_s)
    files = Dir.glob(patterns).map { |file| Path[file].to_posix.to_s }.reject(&.ends_with?(".ebnf.md")) +
            ["cli.md", "inspect.md", "../lang/examples/README.md"].map { |name| (DOCS / name).expand.to_posix.to_s }
    carried = Ctt::Help::TOPICS.flat_map do |topic|
      [topic.human, topic.agent].compact.map { |doc| (DOCS.parent / doc.path).expand.to_posix.to_s }
    end

    files.sort.should eq(carried.sort)
  end
end
