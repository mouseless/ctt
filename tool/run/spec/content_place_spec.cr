require "spec"
require "../src/ctt_run"

module ContentPlaceSamples
  AT = Ctt::Position.new("sample.ctts", 1, 1)

  def self.node(type : String) : Ctt::Trees::Node
    node_type = Ctt::Schemas::NodeType.new(type, "id")

    Ctt::Trees::Node.new(node_type, Hash(String, Ctt::Trees::NodeValue).new, Ctt::Trees::TreeName::Source.new)
  end

  def self.place(*simple_selectors : Ctt::Selectors::SimpleSelector) : Ctt::Syntax::ContentPlace
    kept = Ctt::Syntax::PseudoNode.new("kids", AT, simple_selectors.to_a.map(&.as(Ctt::Selectors::SimpleSelector)))

    Ctt::Syntax::ContentPlace.new("kids", kept: kept)
  end
end

describe Ctt::Syntax::ContentPlace do
  it "picks the items its kept part matches, and tells it picks any" do
    nodes = [ContentPlaceSamples.node("a"), ContentPlaceSamples.node("b"), ContentPlaceSamples.node("b")]
    place = ContentPlaceSamples.place(Ctt::Selectors::TypeSelector.new("b", ContentPlaceSamples::AT))

    place.picked(nodes).should eq(Set{1, 2})
    place.picks_any?(nodes).should be_true
    place.picks_any?(nodes[0, 1]).should be_false
  end

  it "picks the items its kept part places" do
    nodes = [ContentPlaceSamples.node("b"), ContentPlaceSamples.node("a"), ContentPlaceSamples.node("b")]
    last = Ctt::Selectors::PositionSelector.named(Ctt::Selectors::PositionSelector::LAST, ContentPlaceSamples::AT)
    place = ContentPlaceSamples.place(Ctt::Selectors::TypeSelector.new("b", ContentPlaceSamples::AT), last)

    place.picked(nodes).should eq(Set{2})
    place.picks_any?(nodes).should be_true
    place.picks_any?(nodes[0, 2]).should be_false
  end

  it "picks every item without a kept part" do
    place = Ctt::Syntax::ContentPlace.new("kids")

    place.picked([ContentPlaceSamples.node("a")]).should eq(Set{0})
    place.picks_any?([] of Ctt::Trees::Node).should be_false
  end
end
