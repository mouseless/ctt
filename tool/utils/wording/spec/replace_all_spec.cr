require "./spec_helper"

describe "Ctt::Wording#replace_all" do
  it "makes every match the replacement" do
    "A.B.C".wording.replace_all(".", "/").should eq "A/B/C"
  end

  it "keeps a text with no match" do
    "A.B".wording.replace_all("/", ".").should eq "A.B"
  end

  it "puts the new text in as written" do
    "a.b".wording.replace_all(".", "$1").should eq "a$1b"
    "a.b".wording.replace_all(".", "$&").should eq "a$&b"
  end
end
