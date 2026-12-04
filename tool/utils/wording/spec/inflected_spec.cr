require "./spec_helper"

describe "Ctt::Wording#inflected" do
  it "keeps the noun for one and makes it plural otherwise" do
    "value".wording.inflected(1).should eq "value"
    "value".wording.inflected(0).should eq "values"
    "value".wording.inflected(2).should eq "values"
  end
end
