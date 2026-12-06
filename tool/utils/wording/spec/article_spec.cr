require "./spec_helper"

describe "Ctt::Wording#article" do
  it "puts a before ui and uid, read as letters" do
    "ui".wording.article.should eq "a ui"
    "ui-panel".wording.article.should eq "a ui-panel"
    "uid".wording.article.should eq "a uid"
    "uint".wording.article.should eq "a uint"
    "umbrella".wording.article.should eq "an umbrella"
  end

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
      "Usage"         => "a Usage",
      "UsageRecord"   => "a UsageRecord",
      "utensil"       => "a utensil",
      "uranium"       => "a uranium",
      "ubiquitous"    => "a ubiquitous",
      "ukulele"       => "a ukulele",
      "Ulid"          => "a Ulid",
      "Uuid"          => "a Uuid",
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
      "XPath"     => "an XPath",
      "S3Bucket"  => "an S3Bucket",
      "X509Cert"  => "an X509Cert",
      "MValue"    => "an MValue",
      "UValue"    => "a UValue",
      "BTree"     => "a BTree",
    }.each { |text, expected| text.wording.article.should eq expected }
  end
end
