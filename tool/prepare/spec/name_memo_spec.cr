require "spec"
require "../src/ctt_prepare"

def memo_type : Ctt::Schemas::NodeType
  attributes = {
    "baseType" => Ctt::Attributes::Attribute.new("baseType"),
    "name"     => Ctt::Attributes::Attribute.new("name"),
  }

  Ctt::Schemas::NodeType.new("class", "name", attributes)
end

describe Ctt::Schemas::NodeType do
  it "finds an attribute by any spelling of its name, again and again" do
    node_type = memo_type

    2.times do
      node_type.attribute_key("base-type").should eq("baseType")
      node_type.attribute_named("base-type").try(&.key).should eq("baseType")
      node_type.attribute("baseType").try(&.key).should eq("baseType")
      node_type.attribute_key("nothing").should be_nil
      node_type.attribute("base-type").should be_nil
    end
  end

  it "forgets nothing a copy adds" do
    node_type = memo_type
    node_type.attribute_key("size").should be_nil
    added = Ctt::Attributes::Attribute.new("size")
    copy = node_type.copy_with(attributes: node_type.attributes.merge({"size" => added}))

    copy.attribute_key("size").should eq("size")
    copy.attribute("size").should eq(added)
  end
end
