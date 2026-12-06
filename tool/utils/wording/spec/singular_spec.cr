require "./spec_helper"

describe "Ctt::Wording#singular" do
  it "keeps a ve ending that's no f" do
    {
      "Drives"    => "Drive",
      "Curves"    => "Curve",
      "nerves"    => "nerve",
      "Reserves"  => "Reserve",
      "sleeves"   => "sleeve",
      "Knives"    => "Knife",
      "Halves"    => "Half",
      "Wolves"    => "Wolf",
      "Codebases" => "Codebase",
      "Analyses"  => "Analysis",
    }.each { |text, expected| text.wording.singular.should eq expected }
  end

  it "makes the last word singular, the rest as written" do
    {
      "OrderLines"         => "OrderLine",
      "order-lines"        => "order-line",
      "order_lines"        => "order_line",
      "Order lines"        => "Order line",
      "OrderCategories"    => "OrderCategory",
      "SalesPeople"        => "SalesPerson",
      "node_children"      => "node_child",
      "Germans"            => "German",
      "first second words" => "first second word",
    }.each { |text, expected| text.wording.singular.should eq expected }
  end

  it "follows English rules" do
    {
      "Lines"      => "Line",
      "Taxes"      => "Tax",
      "Canvases"   => "Canvas",
      "Gases"      => "Gas",
      "Canvas"     => "Canvas",
      "Gas"        => "Gas",
      "Days"       => "Day",
      "Movies"     => "Movie",
      "Categories" => "Category",
      "Queries"    => "Query",
      "Boxes"      => "Box",
      "Addresses"  => "Address",
      "Wishes"     => "Wish",
      "Switches"   => "Switch",
      "Quizzes"    => "Quiz",
      "Wives"      => "Wife",
      "Halves"     => "Half",
      "Statuses"   => "Status",
      "Buses"      => "Bus",
      "Data"       => "Datum",
      "Media"      => "Medium",
      "Criteria"   => "Criterion",
    }.each { |text, expected| text.wording.singular.should eq expected }
  end

  it "takes an irregular word as the end of the last word" do
    {
      "Firemen"    => "Fireman",
      "SalesWomen" => "SalesWoman",
      "People"     => "Person",
      "Men"        => "Man",
      "Women"      => "Woman",
      "Children"   => "Child",
      "Feet"       => "Foot",
      "Teeth"      => "Tooth",
      "Geese"      => "Goose",
      "Mice"       => "Mouse",
    }.each { |text, expected| text.wording.singular.should eq expected }
  end

  it "keeps an uncountable last word" do
    {
      "Equipment"   => "Equipment",
      "Information" => "Information",
      "Series"      => "Series",
      "Species"     => "Species",
      "News"        => "News",
      "Fish"        => "Fish",
      "Sheep"       => "Sheep",
      "Staff"       => "Staff",
      "OrderStaff"  => "OrderStaff",
    }.each { |text, expected| text.wording.singular.should eq expected }
  end

  it "keeps a last word already singular" do
    {
      "Status"    => "Status",
      "Child"     => "Child",
      "OrderLine" => "OrderLine",
      "Category"  => "Category",
    }.each { |text, expected| text.wording.singular.should eq expected }
  end

  it "keeps the last word's case, all caps included" do
    {
      "ORDER_LINES" => "ORDER_LINE",
      "LINES"       => "LINE",
      "BUS"         => "BUS",
      "BUSES"       => "BUS",
      "PEOPLE"      => "PERSON",
      "STATUS"      => "STATUS",
      "LINE"        => "LINE",
    }.each { |text, expected| text.wording.singular.should eq expected }
  end

  it "takes the s off a word ending in man that isn't a man" do
    {
      "Germans"   => "German",
      "Romans"    => "Roman",
      "Shamans"   => "Shaman",
      "Talismans" => "Talisman",
      "Ottomans"  => "Ottoman",
      "Caimans"   => "Caiman",
      "Caymans"   => "Cayman",
      "German"    => "German",
    }.each { |text, expected| text.wording.singular.should eq expected }
  end

  it "drops the lowercase s off an acronym ending a mixed-case name, the S off constant case" do
    {
      "UserIDs"   => "UserID",
      "OrderSKUs" => "OrderSKU",
      "APIs"      => "API",
      "UserID"    => "UserID",
      "USER_APIS" => "USER_API",
      "APIS"      => "API",
    }.each { |text, expected| text.wording.singular.should eq expected }
  end

  it "knows more words" do
    {
      "Bonus"     => "Bonus",
      "Bonuses"   => "Bonus",
      "Census"    => "Census",
      "Corpus"    => "Corpus",
      "Genus"     => "Genus",
      "Plus"      => "Plus",
      "Octopuses" => "Octopus",
      "Faxes"     => "Fax",
      "Safes"     => "Safe",
      "Software"  => "Software",
    }.each { |text, expected| text.wording.singular.should eq expected }
  end
end
