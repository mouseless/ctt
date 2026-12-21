require "spec"
require "../src/ctt_run"

module AutomatonSamples
  def self.automaton(sheet : String) : Ctt::Transforming::Automaton
    parsed, _ = Ctt::Parsing::Parser.new(sheet, "sample.ctts").parse_all
    rules = parsed.items.compact_map(&.as?(Ctt::Syntax::Rules)).flat_map(&.rules)

    Ctt::Transforming::Automaton.new(rules)
  end

  def self.node(type : String, owner : Ctt::Trees::Node? = nil) : Ctt::Trees::Node
    node_type = Ctt::Schemas::NodeType.new(type, "id")
    values = Hash(String, Ctt::Trees::NodeValue).new

    Ctt::Trees::Node.new(node_type, values, Ctt::Trees::TreeName::Source.new, owner, ("kids" if owner))
  end
end

describe Ctt::Transforming::Automaton do
  it "gives nodes entered alike one state" do
    automaton = AutomatonSamples.automaton("@source { a b { x: 1; } a > c { y: 1; } }")
    root = automaton.enter(AutomatonSamples.node("a"), nil)
    first = automaton.enter(AutomatonSamples.node("b"), root)
    second = automaton.enter(AutomatonSamples.node("b"), root)

    second.should eq(first)
    second.matched.should be(first.matched)
    second.open.should be(first.open)
  end

  it "keeps states apart as their nodes differ" do
    automaton = AutomatonSamples.automaton("@source { a b { x: 1; } a > c { y: 1; } }")
    root = automaton.enter(AutomatonSamples.node("a"), nil)
    under = automaton.enter(AutomatonSamples.node("b"), root)
    child = automaton.enter(AutomatonSamples.node("c"), root)
    deeper = automaton.enter(AutomatonSamples.node("c"), under)

    [root.id, under.id, child.id, deeper.id].uniq.size.should eq(4)
    automaton.matches?(under, 0).should be_true
    automaton.matches?(child, 1).should be_true
    automaton.matches?(deeper, 1).should be_false
  end

  it "opens only what a descendant can follow" do
    automaton = AutomatonSamples.automaton("@source { a > c { y: 1; } a d { z: 1; } }")
    root = automaton.enter(AutomatonSamples.node("a"), nil)
    under = automaton.enter(AutomatonSamples.node("b"), root)
    deeper = automaton.enter(AutomatonSamples.node("d"), under)
    lost = automaton.enter(AutomatonSamples.node("c"), under)

    under.open.should eq(Set{ {1, 0} })
    automaton.matches?(deeper, 1).should be_true
    automaton.matches?(lost, 0).should be_false
  end
end
