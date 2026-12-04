require "./spec_helper"

describe "Ctt::Wording.memoized" do
  it "gives each call its own list, so a caller changing one changes no later call" do
    "FirstLast".wording.words << "Extra"

    "FirstLast".wording.words.should eq ["First", "Last"]
  end

  it "keeps the arguments a call had, so a caller changing them changes no later call" do
    words = ["First"]
    "FirstLast".wording.without_words(words).should eq "Last"
    words << "Last"

    "FirstLast".wording.without_words(["First"]).should eq "Last"
    "FirstLast".wording.without_words(["First", "Last"]).should eq ""
  end
end
