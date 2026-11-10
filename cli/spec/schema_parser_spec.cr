require "./spec_helper"

def definitions(source : String) : Array(Bake::Syntax::AnnotationDefinition)
  Bake::Parsing::Parser.parse(source, "spec").annotations
end

def layer_entries(source : String) : Array(Bake::Syntax::LayerEntry)
  Bake::Parsing::Parser.parse(source, "spec").items.compact_map(&.as?(Bake::Syntax::LayerEntry))
end

# TEMP: DefineParser is gone; each example is rewritten against the parser
# replacing it, `@layer`'s or `@source schema`'s, once that's built.
describe "DefineParser" do
  pending "reads an annotation's properties, with a list and an optional type" do # TEMP: until its case migrates
    source = "define annotation {\n  ui-route { target: type, method; path: string?; }\n}\n"

    actual = definitions(source).first.settings.map { |setting| {setting.name, setting.values.map(&.text), setting.values.first.optional} }

    actual.should eq([{"target", ["type", "method"], false}, {"path", ["string"], true}])
  end

  pending "reads a bare layer entry, placed last" do # TEMP: until its case migrates
    source = "define layer {\n  level { infra; }\n}\n"

    actual = layer_entries(source).first

    {actual.axis, actual.name, actual.placement}.should eq({"level", "infra", nil})
  end

  pending "rejects an axis other than tier and level" do # TEMP: until its case migrates
    source = "define layer {\n  stage { infra; }\n}\n"

    actual = expect_raises(Bake::Error) { layer_entries(source) }

    actual.message.should eq("spec:2:3: error: expected 'tier' or 'level', found 'stage'")
  end

  pending "rejects a placement it doesn't know" do # TEMP: until its case migrates
    source = "define layer {\n  tier { theme { behind: main; } }\n}\n"

    actual = expect_raises(Bake::Error) { layer_entries(source) }

    actual.message.should eq("spec:2:18: error: unknown placement 'behind'; use at, before or after")
  end

  pending "requires the ';' after a setting, the last one too" do # TEMP: until its case migrates
    source = "define annotation {\n  entity { target: type }\n}\n"

    actual = expect_raises(Bake::Error) { definitions(source) }

    actual.message.should eq("spec:2:25: error: expected ';' before '}'")
  end

  pending "rejects an annotation written as a setting" do # TEMP: until its case migrates
    source = "define annotation {\n  entity: type;\n}\n"

    actual = expect_raises(Bake::Error) { definitions(source) }

    actual.message.should eq("spec:2:3: error: expected an annotation, as in 'entity { ... }'")
  end
end
