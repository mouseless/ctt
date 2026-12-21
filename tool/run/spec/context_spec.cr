require "spec"
require "../src/ctt_run"

module ContextSamples
  def self.node : Ctt::Trees::Node
    node_type = Ctt::Schemas::NodeType.new("Class", "id")

    Ctt::Trees::Node.new(node_type, Hash(String, Ctt::Trees::NodeValue).new, Ctt::Trees::TreeName::Source.new)
  end
end

describe Ctt::Functions::Context do
  it "tests a node applying the context it was bound with, every time" do
    node = ContextSamples.node
    applying = Ctt::Functions::Applying.new(Ctt::Functions::Context.judging(node))

    applying.testing(node).applying.should be(applying)
    applying.testing(node).applying.should be(applying)
  end

  it "tests a node applying the context it was first tested from" do
    node = ContextSamples.node
    tested = Ctt::Functions::Context.judging(node).testing(node)
    applying = tested.applying.should_not be_nil

    Ctt::Functions::Applying.new(tested).testing(node).applying.should be(applying)
    applying.context.applying.should be_nil
  end

  it "shares one empty config among the contexts made without one" do
    node = ContextSamples.node
    made = Ctt::Functions::Context.judging(node)
    tested = made.testing(node)

    made.config.should be_empty
    tested.config.should be(made.config)
    Ctt::Functions::Context.judging(node).config.should be(made.config)
  end
end
