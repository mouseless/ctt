require "./spec_helper"

describe "Ctt::Wording#plural" do
  it "makes the last word plural, the rest as written" do
    {
      "OrderLine"     => "OrderLines",
      "order-line"    => "order-lines",
      "order_line"    => "order_lines",
      "Order line"    => "Order lines",
      "OrderCategory" => "OrderCategories",
      "SalesPerson"   => "SalesPeople",
      "node_child"    => "node_children",
    }.each { |text, expected| text.wording.plural.should eq expected }
  end

  it "follows English rules" do
    {
      "Tax"       => "Taxes",
      "Canvas"    => "Canvases",
      "Gas"       => "Gases",
      "Line"      => "Lines",
      "Day"       => "Days",
      "Movie"     => "Movies",
      "Category"  => "Categories",
      "Query"     => "Queries",
      "Box"       => "Boxes",
      "Address"   => "Addresses",
      "Wish"      => "Wishes",
      "Switch"    => "Switches",
      "Quiz"      => "Quizzes",
      "Wife"      => "Wives",
      "Half"      => "Halves",
      "Status"    => "Statuses",
      "Bus"       => "Buses",
      "Datum"     => "Data",
      "Medium"    => "Media",
      "Criterion" => "Criteria",
    }.each { |text, expected| text.wording.plural.should eq expected }
  end

  it "takes an irregular word as the end of the last word" do
    {
      "Fireman"    => "Firemen",
      "SalesWoman" => "SalesWomen",
      "Person"     => "People",
      "Man"        => "Men",
      "Woman"      => "Women",
      "Child"      => "Children",
      "Foot"       => "Feet",
      "Tooth"      => "Teeth",
      "Goose"      => "Geese",
      "Mouse"      => "Mice",
    }.each { |text, expected| text.wording.plural.should eq expected }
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
    }.each { |text, expected| text.wording.plural.should eq expected }
  end

  it "keeps a last word already plural" do
    {
      "Children"   => "Children",
      "People"     => "People",
      "OrderLines" => "OrderLines",
      "Categories" => "Categories",
    }.each { |text, expected| text.wording.plural.should eq expected }
  end

  it "keeps the last word's case, all caps included" do
    {
      "ORDER_LINE"    => "ORDER_LINES",
      "LINE"          => "LINES",
      "GET_HTML_PAGE" => "GET_HTML_PAGES",
      "PERSON"        => "PEOPLE",
      "STATUS"        => "STATUSES",
      "STAFF"         => "STAFF",
      "LINES"         => "LINES",
    }.each { |text, expected| text.wording.plural.should eq expected }
  end

  it "puts an s on a word ending in man that isn't a man" do
    {
      "German"      => "Germans",
      "Roman"       => "Romans",
      "Shaman"      => "Shamans",
      "Talisman"    => "Talismans",
      "Ottoman"     => "Ottomans",
      "Caiman"      => "Caimans",
      "Cayman"      => "Caymans",
      "OrderGerman" => "OrderGermans",
      "GERMAN"      => "GERMANS",
      "Germans"     => "Germans",
    }.each { |text, expected| text.wording.plural.should eq expected }
  end

  it "puts a lowercase s on an acronym ending a mixed-case name, not on constant case" do
    {
      "UserID"   => "UserIDs",
      "OrderSKU" => "OrderSKUs",
      "MyAPI"    => "MyAPIs",
      "UserIDs"  => "UserIDs",
      "USER_API" => "USER_APIS",
      "API"      => "APIS",
    }.each { |text, expected| text.wording.plural.should eq expected }
  end

  it "knows more words" do
    {
      "Bonus"    => "Bonuses",
      "Census"   => "Censuses",
      "Corpus"   => "Corpuses",
      "Plus"     => "Pluses",
      "Safe"     => "Safes",
      "Fax"      => "Faxes",
      "Software" => "Software",
      "Feedback" => "Feedback",
      "Info"     => "Info",
      "Research" => "Research",
      "Advice"   => "Advice",
    }.each { |text, expected| text.wording.plural.should eq expected }
  end
end
