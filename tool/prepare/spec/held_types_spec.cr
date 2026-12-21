require "spec"
require "../src/ctt_prepare"

def holding(name : String, node_types : Array(String)) : Ctt::Attributes::Attribute
  Ctt::Attributes::Attribute.new(name, Ctt::Attributes::AttributeType::NodeType, node_types: node_types)
end

describe Ctt::Schemas::Schema do
  it "gives the types an attribute holds, again and again" do
    schema = Ctt::Schemas::Schema.empty("id")
    schema.define("leaf")
    attribute = holding("leaves", ["Leaf", "Missing"])

    2.times { schema.held_types(attribute).map(&.name).should eq(["Leaf"]) }
  end

  it "gives a type defined after it was first asked" do
    schema = Ctt::Schemas::Schema.empty("id")
    attribute = holding("leaves", ["Leaf"])
    schema.held_types(attribute).should be_empty

    schema.define("leaf")

    schema.held_types(attribute).map(&.name).should eq(["Leaf"])
  end

  it "gives a type as its attributes are declared, not as it was" do
    schema = Ctt::Schemas::Schema.empty("id")
    schema.define("leaf")
    attribute = holding("leaves", ["Leaf"])
    schema.held_types(attribute).first.attributes.should be_empty

    schema.declare("leaf", Ctt::Attributes::Attribute.new("size"))

    schema.held_types(attribute).first.attributes.keys.should eq(["size"])
  end

  it "gives no types for an attribute holding values" do
    schema = Ctt::Schemas::Schema.empty("id")
    schema.define("leaf")

    schema.held_types(Ctt::Attributes::Attribute.new("size")).should be_empty
  end
end

describe Ctt::Attributes::Attribute do
  it "flattens its unions' value types, again and again" do
    text = Ctt::Attributes::StringType.new
    union = Ctt::Attributes::UnionType.new([Ctt::Attributes::ValueMember.new(text).as(Ctt::Attributes::UnionMember)])
    attribute = Ctt::Attributes::Attribute.new("size", data_type: union)

    2.times { attribute.flat_types.should eq([text] of Ctt::Attributes::DataType) }
  end

  it "gives the same enum its unions hold, again and again" do
    listed = Ctt::Attributes::EnumType.new(["small", "large"])
    union = Ctt::Attributes::UnionType.new([Ctt::Attributes::ValueMember.new(listed).as(Ctt::Attributes::UnionMember)])
    attribute = Ctt::Attributes::Attribute.new("size", data_type: union)

    2.times { attribute.enum_type.should eq(listed) }
    Ctt::Attributes::Attribute.new("size").enum_type.should be_nil
  end
end

describe Ctt::Attributes::DataType do
  it "takes names only when its flat types list values but no free text" do
    listed = Ctt::Attributes::EnumType.new(["small", "large"]).as(Ctt::Attributes::DataType)
    text = Ctt::Attributes::StringType.new.as(Ctt::Attributes::DataType)

    Ctt::Attributes::DataType.names_only?([listed]).should be_true
    Ctt::Attributes::DataType.names_only?([listed, text]).should be_false
    Ctt::Attributes::DataType.names_only?([text]).should be_false
  end
end
