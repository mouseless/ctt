require "./spec_helper"

describe "Ctt::Wording#split" do
  it "gives the parts between each separator" do
    "A.B".wording.split(".").should eq ["A", "B"]
    "first second words".wording.split(" ").should eq ["first", "second", "words"]
  end

  it "gives the whole text when the separator never comes" do
    "A".wording.split(".").should eq ["A"]
  end
end
