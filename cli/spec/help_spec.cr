require "./spec_helper"

HELP_SAMPLES = Path[__DIR__] / "help"

# input.md uses every conversion once; people.txt and agent.md are what each
# reader gets, people.styled.txt on a terminal.
describe Bake::Help do
  it "converts a doc for people" do
    Bake::Help.new(false).convert(sample_doc).should eq(File.read(HELP_SAMPLES / "people.txt"))
  end

  it "styles a doc for people on a terminal" do
    paint = Bake::Output::Paint.new(true, Path[Dir.current])
    expected = styled(File.read(HELP_SAMPLES / "people.styled.txt"), Path[Dir.current])

    Bake::Help.new(false, paint).convert(sample_doc).should eq(expected)
  end

  it "converts a doc for an agent" do
    Bake::Help.new(true).convert(sample_doc).should eq(File.read(HELP_SAMPLES / "agent.md"))
  end
end

# Read as if it sat in docs/language/, so its links reach the carried docs.
private def sample_doc : Bake::Help::Doc
  Bake::Help::Doc.new("language/sample.md", File.read(HELP_SAMPLES / "input.md"))
end
