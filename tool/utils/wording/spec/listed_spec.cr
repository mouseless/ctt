require "./spec_helper"

describe "Ctt::Wording.listed" do
  it "joins with commas and the conjunction before the last" do
    Ctt::Wording.listed(["a", "b", "c"]).should eq "a, b and c"
    Ctt::Wording.listed(["a", "b"]).should eq "a and b"
    Ctt::Wording.listed(["a", "b", "c"], "or").should eq "a, b or c"
  end

  it "gives one item alone, and none as an empty text" do
    Ctt::Wording.listed(["a"]).should eq "a"
    Ctt::Wording.listed([] of String).should eq ""
  end
end
