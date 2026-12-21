require "spec"
require "../src/ctt_run"

module BoundMatching
  def self.rule(sheet : String) : Ctt::Syntax::Rule
    parsed, _ = Ctt::Parsing::Parser.new(sheet, "sample.ctts").parse_all

    parsed.items.compact_map(&.as?(Ctt::Syntax::Rules)).flat_map(&.rules).first
  end

  def self.node(type : String, owner : Ctt::Trees::Node? = nil, label : String? = nil) : Ctt::Trees::Node
    node_type = Ctt::Schemas::NodeType.new(type, "id")
    values = Hash(String, Ctt::Trees::NodeValue).new
    label.try { |text| values["label"] = Ctt::Trees::Value.new(text) }

    Ctt::Trees::Node.new(node_type, values, Ctt::Trees::TreeName::Source.new, owner, ("kids" if owner))
  end

  def self.context(node : Ctt::Trees::Node) : Ctt::Functions::Context
    Ctt::Functions::Context.judging(node, config: {"--size" => Ctt::Trees::Value.new("big")})
  end
end

describe Ctt::Syntax::Rule do
  it "matches a node by its computed selector as the selector bound to its context does" do
    rule = BoundMatching.rule(%(@source { a > b[label=var(--size)] { x: 1; } }))
    root = BoundMatching.node("a")
    other = BoundMatching.node("c")
    nodes = [
      BoundMatching.node("b", root, "big"), BoundMatching.node("b", root, "small"),
      BoundMatching.node("b", other, "big"), BoundMatching.node("c", root, "big"),
    ]

    matched = nodes.map { |node| rule.matches?(node, BoundMatching.context(node)) }
    bound = nodes.map { |node| rule.selectors.any?(&.bound(BoundMatching.context(node)).matches?(node)) }

    matched.should eq([true, false, false, false])
    matched.should eq(bound)
  end

  it "matches a node by its fixed selector without a context's help" do
    rule = BoundMatching.rule(%(@source { a > b { x: 1; } }))
    root = BoundMatching.node("a")
    node = BoundMatching.node("b", root)

    rule.matches?(node, BoundMatching.context(node)).should be_true
    rule.matches?(root, BoundMatching.context(root)).should be_false
  end
end
