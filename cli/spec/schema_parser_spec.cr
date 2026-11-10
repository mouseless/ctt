require "./spec_helper"

# TEMP: pending until `@source schema` reads kinds and attributes; the helper
# and the shapes it returns follow that parser once it's built.
def schema_entries(source : String) : Array(Bake::Syntax::AnnotationDefinition)
  Bake::Parsing::Parser.parse(source, "spec").annotations
end

describe "SchemaParser" do
  pending "reads a kind's attributes, with a list and an optional one" do
    source = "@source schema {\n  type { aliases: string*; dir: string?; }\n}\n"

    actual = schema_entries(source).first.settings.map { |setting| {setting.name, setting.values.map(&.text), setting.values.first.optional} }

    actual.should eq([{"aliases", ["string"], false}, {"dir", ["string"], true}])
  end

  pending "requires the ';' after an attribute, the last one too" do
    source = "@source schema {\n  type { entity: mark? }\n}\n"

    actual = expect_raises(Bake::Error) { schema_entries(source) }

    actual.message.should eq("spec:2:24: error: expected ';' before '}' [syntax-error]")
  end

  pending "reads an attribute at the block's top level as the root's" do
    source = "@source schema {\n  entity: mark?;\n}\n"

    actual = schema_entries(source).map(&.name)

    actual.should eq(["entity"])
  end
end
