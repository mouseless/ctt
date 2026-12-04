require "./spec_helper"

describe "Ctt::Wording#article" do
  it "puts a before a consonant and an before a vowel" do
    "string".wording.article.should eq "a string"
    "integer".wording.article.should eq "an integer"
    "object".wording.article.should eq "an object"
  end

  it "puts a where a vowel sounds as y or w" do
    {
      "user"          => "a user",
      "User"          => "a User",
      "UserGroup"     => "a UserGroup",
      "unit"          => "a unit",
      "universal"     => "a universal",
      "usual"         => "a usual",
      "utility"       => "a utility",
      "uri"           => "a uri",
      "url"           => "a url",
      "euro"          => "a euro",
      "one"           => "a one",
      "once"          => "a once",
      "uninstalled"   => "an uninstalled",
      "unimportant"   => "an unimportant",
      "under"         => "an under",
      "update"        => "an update",
      "uninitialized" => "an uninitialized",
    }.each { |text, expected| text.wording.article.should eq expected }
  end

  it "puts an where the h is silent" do
    {
      "hour"    => "an hour",
      "Hourly"  => "an Hourly",
      "honest"  => "an honest",
      "honor"   => "an honor",
      "honour"  => "an honour",
      "heir"    => "an heir",
      "hash"    => "a hash",
      "history" => "a history",
    }.each { |text, expected| text.wording.article.should eq expected }
  end

  it "reads an all-caps first word letter by letter" do
    {
      "XML"       => "an XML",
      "XMLParser" => "an XMLParser",
      "SQL"       => "an SQL",
      "HTML"      => "an HTML",
      "API"       => "an API",
      "ID"        => "an ID",
      "URL"       => "a URL",
      "UIData"    => "a UIData",
      "CSV"       => "a CSV",
      "JSON"      => "a JSON",
      "A"         => "an A",
      "Id"        => "an Id",
    }.each { |text, expected| text.wording.article.should eq expected }
  end
end
