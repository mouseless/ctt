require "./spec_helper"

describe "Ctt::Wording#words" do
  it "splits where a capital follows a lowercase letter" do
    "OrderLine".wording.words.should eq ["Order", "Line"]
  end

  it "keeps a capital run one word, its last capital starting the next" do
    "UIData".wording.words.should eq ["UI", "Data"]
    "XMLParser".wording.words.should eq ["XML", "Parser"]
    "GetHTMLPage2".wording.words.should eq ["Get", "HTML", "Page2"]
  end

  it "keeps a plural acronym's s with it" do
    "UserIDs".wording.words.should eq ["User", "IDs"]
    "imageURLs".wording.words.should eq ["image", "URLs"]
    "ListAPIs".wording.words.should eq ["List", "APIs"]
    "APIsForUser".wording.words.should eq ["APIs", "For", "User"]
    "IDs".wording.words.should eq ["IDs"]
  end

  it "still starts a word at a capital before a longer lowercase run" do
    "XMLSchema".wording.words.should eq ["XML", "Schema"]
  end

  it "keeps a run alone or at the end whole" do
    "XML".wording.words.should eq ["XML"]
    "ParseXML".wording.words.should eq ["Parse", "XML"]
  end

  it "keeps a digit with the word before it" do
    "OrderV2".wording.words.should eq ["Order", "V2"]
    "Line2Item".wording.words.should eq ["Line2", "Item"]
  end

  it "splits at a dash, an underscore or a space, dropping it" do
    "order-line".wording.words.should eq ["order", "line"]
    "order_line".wording.words.should eq ["order", "line"]
    "order line".wording.words.should eq ["order", "line"]
  end

  it "gives no empty word" do
    "order--line".wording.words.should eq ["order", "line"]
    "-order-".wording.words.should eq ["order"]
  end

  it "keeps a lowercase text whole" do
    "order".wording.words.should eq ["order"]
  end

  it "gives no word for an empty text" do
    "".wording.words.should be_empty
  end
end
