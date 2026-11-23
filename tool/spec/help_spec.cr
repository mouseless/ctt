require "./spec_helper"

HELP_SAMPLES = Path[__DIR__] / "help"

describe Ctt::Help do
  it "converts a doc for people" do
    Ctt::Help.new(false).convert(sample_doc).should eq(File.read(HELP_SAMPLES / "people.txt"))
  end

  it "styles a doc for people on a terminal" do
    paint = Ctt::Output::Paint.new(true, Path[Dir.current])
    expected = styled(File.read(HELP_SAMPLES / "people.styled.txt"), Path[Dir.current])

    Ctt::Help.new(false, paint).convert(sample_doc).should eq(expected)
  end

  it "converts a doc for an agent" do
    Ctt::Help.new(true).convert(sample_doc).should eq(File.read(HELP_SAMPLES / "agent.md"))
  end

  it "leads an agent nowhere from a link to another folder's index" do
    doc = Ctt::Help::Doc.new("lang/sample.md", "See [examples/](examples/README.md).\n")

    Ctt::Help.new(true).convert(doc).should eq("See examples/.\n")
  end
end

private def sample_doc : Ctt::Help::Doc
  Ctt::Help::Doc.new("lang/sample.md", File.read(HELP_SAMPLES / "input.md"))
end
