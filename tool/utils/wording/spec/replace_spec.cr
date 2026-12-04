require "./spec_helper"

describe "Ctt::Wording#replace" do
  it "makes the first match the replacement" do
    "A.B.C".wording.replace(".", "/").should eq "A/B.C"
  end

  it "keeps a text with no match" do
    "A.B".wording.replace("/", ".").should eq "A.B"
  end
end
