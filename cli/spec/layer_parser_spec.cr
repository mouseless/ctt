require "./spec_helper"

# TEMP: pending until `@layer` is built; the helper follows its parser then.
def layer_entries(source : String) : Array(Bake::Syntax::LayerEntry)
  Bake::Parsing::Parser.parse(source, "spec").items.compact_map(&.as?(Bake::Syntax::LayerEntry))
end

describe "LayerParser" do
  pending "reads an entry with no index, placed last" do
    source = "@layer {\n  level { infra {} }\n}\n"

    actual = layer_entries(source).first

    {actual.axis, actual.name, actual.placement}.should eq({"level", "infra", nil})
  end

  pending "rejects an axis other than tier and level" do
    source = "@layer {\n  stage { infra {} }\n}\n"

    actual = expect_raises(Bake::Error) { layer_entries(source) }

    actual.message.should eq("spec:2:3: error: expected 'tier' or 'level', found 'stage' [syntax-error]")
  end

  pending "rejects an index it doesn't know" do
    source = "@layer {\n  tier { theme { index: behind(main); } }\n}\n"

    actual = expect_raises(Bake::Error) { layer_entries(source) }

    actual.message.should eq("spec:2:25: error: expected first, last, after() or before(), found 'behind' [syntax-error]")
  end
end
