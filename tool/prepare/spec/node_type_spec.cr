require "spec"
require "../src/ctt_prepare"

module NodeTypeSamples
  def self.attribute(
    key : String,
    kind : Ctt::Attributes::AttributeType,
    node_types : Array(String) = [] of String,
  ) : Ctt::Attributes::Attribute
    Ctt::Attributes::Attribute.new(key, kind, node_types: node_types)
  end
end

describe Ctt::Schemas::NodeType do
  it "is named inline by its last nested word, in any case" do
    node_type = Ctt::Schemas::NodeType.new("class--method", "name")

    node_type.named_inline?("method").should be_true
    node_type.named_inline?("Method").should be_true
    node_type.named_inline?("class").should be_false
  end

  it "is never named inline without a nested word" do
    Ctt::Schemas::NodeType.new("method", "name").named_inline?("method").should be_false
  end

  it "is named inline again as it is copied" do
    node_type = Ctt::Schemas::NodeType.new("class--method", "name").copy_with(exact: true)

    node_type.named_inline?("method").should be_true
  end

  it "keeps the keys of the attributes that can hold child nodes, in their order" do
    attributes = {
      "name"    => Ctt::Attributes::Attribute.new("name"),
      "methods" => NodeTypeSamples.attribute("methods", :node_type, ["method"]),
      "base"    => NodeTypeSamples.attribute("base", :ref, ["type"]),
      "flag"    => NodeTypeSamples.attribute("flag", :mark),
      "body"    => NodeTypeSamples.attribute("body", :node_type, ["block"]),
    }
    node_type = Ctt::Schemas::NodeType.new("type", "name").copy_with(attributes: attributes)

    node_type.child_keys.should eq(["methods", "body"])
  end
end
