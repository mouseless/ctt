require "./spec_helper"

describe "Ctt::Wording#replace" do
  it "makes the first match the replacement" do
    "A.B.C".wording.replace(".", "/").should eq "A/B.C"
  end

  it "keeps a text with no match" do
    "A.B".wording.replace("/", ".").should eq "A.B"
  end

  it "puts the new text in as written" do
    "a.b".wording.replace(".", "$1").should eq "a$1b"
    "a.b".wording.replace(".", "$&").should eq "a$&b"
  end
end
