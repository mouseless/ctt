require "./spec_helper"

describe "Ctt::Wording#without_words" do
  it "takes out the given words, the rest as written" do
    "GetSettings".wording.without_words(["Get", "Set"]).should eq "Settings"
    "LastWord".wording.without_words(["Last"]).should eq "Word"
  end

  it "takes out whole words only" do
    "GetSettings".wording.without_words(["Set"]).should eq "GetSettings"
  end

  it "gives an empty text when every word goes" do
    "Get".wording.without_words(["Get"]).should eq ""
  end

  it "takes out the separators after a word, or before it when it's last" do
    {
      {"get-settings-list", "settings"} => "get-list",
      {"get-settings", "settings"}      => "get",
      {"get-settings", "get"}           => "settings",
      {"Get Settings Now", "Settings"}  => "Get Now",
      {"get__settings--list", "get"}    => "settings--list",
      {"get-settings-list", "list"}     => "get-settings",
    }.each { |(text, word), expected| text.wording.without_words([word]).should eq expected }
  end
end
