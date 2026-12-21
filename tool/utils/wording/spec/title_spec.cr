require "./spec_helper"

describe "Ctt::Wording#title" do
  it "keeps a small word lowercase after the first, as title.md shows" do
    "PlacedAt".wording.title.should eq "Placed at"
    "at-home".wording.title.should eq "At Home"
  end

  it "converts every case of OrderLine" do
    {
      "order-line" => "Order Line",
      "order_line" => "Order Line",
      "orderLine"  => "Order Line",
      "OrderLine"  => "Order Line",
      "ORDER_LINE" => "Order Line",
      "Order Line" => "Order Line",
      "Order line" => "Order Line",
      "ORDERLINE"  => "Orderline",
      "orderline"  => "Orderline",
    }.each { |text, expected| text.wording.title.should eq expected }
  end

  it "converts every case of GetHTMLPage2, a capital run and a digit" do
    {
      "get-html-page2" => "Get Html Page2",
      "get_html_page2" => "Get Html Page2",
      "getHTMLPage2"   => "Get HTML Page2",
      "GetHTMLPage2"   => "Get HTML Page2",
      "GET_HTML_PAGE2" => "Get Html Page2",
      "Get HTML Page2" => "Get HTML Page2",
      "Get HTML page2" => "Get HTML Page2",
      "GETHTMLPAGE2"   => "Gethtmlpage2",
      "gethtmlpage2"   => "Gethtmlpage2",
    }.each { |text, expected| text.wording.title.should eq expected }
  end

  it "converts a word, an ID, digits and stray separators" do
    {
      ""                => "",
      "a"               => "A",
      "A"               => "A",
      "Id"              => "Id",
      "ID"              => "Id",
      "OrderV2"         => "Order V2",
      "Line2Item"       => "Line2 Item",
      "-order-"         => "Order",
      "order--line"     => "Order Line",
      "order_line-item" => "Order Line Item",
      "order  line"     => "Order Line",
    }.each { |text, expected| text.wording.title.should eq expected }
  end

  it "keeps the small words lowercase but the first" do
    "ActionsAsButtons".wording.title.should eq "Actions as Buttons"
    "AsButtons".wording.title.should eq "As Buttons"
    "TheEndOfTheLine".wording.title.should eq "The End of the Line"
  end

  it "keeps no capital run from a kebab text" do
    "get-html-page".wording.title.should eq "Get Html Page"
  end

  it "has every small word: a, an, the, and, as, but, if, nor, or, so, yet, at, by, for, in, of, off, on, to, " \
     "up and via" do
    %w(a an the and as but if nor or so yet at by for in of off on to up via).each do |word|
      "first #{word} last".wording.title.should eq "First #{word} Last"
    end
  end

  it "converts the names lang/ discusses" do
    {
      "GetUsers"   => "Get Users",
      "apiUrl"     => "Api Url",
      "apiURL"     => "Api URL",
      "uiData"     => "Ui Data",
      "UIData"     => "UI Data",
      "XMLParser"  => "XML Parser",
      "OrderV2"    => "Order V2",
      "Sale Order" => "Sale Order",
      "MyAPI"      => "My API",
      "UserIDs"    => "User IDs",
      "API"        => "Api",
    }.each { |text, expected| text.wording.title.should eq expected }
  end

  it "converts baked's names" do
    {
      "ConfigureSwaggerUIOptions" => "Configure Swagger UI Options",
      "CreatingALayer"            => "Creating a Layer",
      "MethodsOfAClass"           => "Methods of a Class",
      "CustomMySQL57Dialect"      => "Custom My SQL57 Dialect",
      "CustomPostgreSQL83Dialect" => "Custom Postgre SQL83 Dialect",
      "GetCSharpFriendlyFullName" => "Get C Sharp Friendly Full Name",
      "I18nDescriptor"            => "I18n Descriptor",
      "INHibernateLogger"         => "IN Hibernate Logger",
      "SQLiteConfiguration"       => "SQ Lite Configuration",
      "Int32"                     => "Int32",
      "ToBase64Url"               => "To Base64 Url",
      "ToUtf8String"              => "To Utf8 String",
      "LayerXConfigurationA"      => "Layer X Configuration a",
    }.each { |text, expected| text.wording.title.should eq expected }
  end

  it "converts Humanizer's samples" do
    {
      "SomeWords"                     => "Some Words",
      "SOME words TOGETHER"           => "SOME Words TOGETHER",
      "customer_first_name goes here" => "Customer First Name Goes Here",
      " customer__first--name"        => "Customer First Name",
      "_customer-first-name"          => "Customer First Name",
      "CUStomer"                      => "CU Stomer",
      "Some wordsTo be Underscored"   => "Some Words to Be Underscored",
      "title case"                    => "Title Case",
    }.each { |text, expected| text.wording.title.should eq expected }
  end
end
