require "./spec_helper"

def definitions(source : String) : Array(Bake::Syntax::AnnotationDefinition)
  Bake::Parsing::Parser.parse(source, "spec").annotations
end

def layer_entries(source : String) : Array(Bake::Syntax::LayerEntry)
  Bake::Parsing::Parser.parse(source, "spec").items.compact_map(&.as?(Bake::Syntax::LayerEntry))
end

describe Bake::Parsing::DefineParser do
  it "reads an annotation's properties, with alternatives and optional types" do
    source = "define annotation {\n  ui-route { target: type | method; path: string?; }\n}\n"

    actual = definitions(source).first.properties

    actual.should eq({"target" => ["type", "method"], "path" => ["string"]})
  end

  it "reads a bare layer entry, placed last" do
    source = "define layer {\n  level { infra; }\n}\n"

    actual = layer_entries(source).first

    {actual.axis, actual.name, actual.placement}.should eq({"level", "infra", nil})
  end

  it "rejects an axis other than tier and level" do
    source = "define layer {\n  stage { infra; }\n}\n"

    actual = expect_raises(Bake::Error) { layer_entries(source) }

    actual.message.should eq("spec:2:3: error: expected 'tier' or 'level', found 'stage'")
  end

  it "rejects a placement it doesn't know" do
    source = "define layer {\n  tier { theme { behind: main; } }\n}\n"

    actual = expect_raises(Bake::Error) { layer_entries(source) }

    actual.message.should eq("spec:2:18: error: unknown placement 'behind'; use at, before or after")
  end

  it "rejects an annotation written as a setting" do
    source = "define annotation {\n  entity: type;\n}\n"

    actual = expect_raises(Bake::Error) { definitions(source) }

    actual.message.should eq("spec:2:3: error: expected an annotation, as in 'entity { ... }'")
  end
end
