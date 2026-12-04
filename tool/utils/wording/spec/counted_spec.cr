require "./spec_helper"

describe "Ctt::Wording#counted" do
  it "puts the number before its noun" do
    "line".wording.counted(0).should eq "0 lines"
    "line".wording.counted(1).should eq "1 line"
    "line".wording.counted(3).should eq "3 lines"
  end
end
