require "./spec_helper"

describe "Ctt::Wording#replace_all" do
  it "makes every match the replacement" do
    "A.B.C".wording.replace_all(".", "/").should eq "A/B/C"
  end

  it "keeps a text with no match" do
    "A.B".wording.replace_all("/", ".").should eq "A.B"
  end
end
