require "./spec_helper"

def names(source : String) : Array(String)
  Bake::Tokenizer.new(source, "spec").tokens.select(&.kind.name?).map(&.text)
end

describe Bake::Tokenizer do
  it "reads a later segment starting with a digit as part of the name" do
    source = "item-2 h1--level-3"

    actual = names(source)

    actual.should eq(["item-2", "h1--level-3"])
  end
end
