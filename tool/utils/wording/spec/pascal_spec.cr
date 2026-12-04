require "./spec_helper"

describe "Ctt::Wording#pascal" do
  it "converts every case of OrderLine" do
    {
      "order-line" => "OrderLine",
      "order_line" => "OrderLine",
      "orderLine"  => "OrderLine",
      "OrderLine"  => "OrderLine",
      "ORDER_LINE" => "OrderLine",
      "Order Line" => "OrderLine",
      "Order line" => "OrderLine",
      "ORDERLINE"  => "Orderline",
      "orderline"  => "Orderline",
    }.each { |text, expected| text.wording.pascal.should eq expected }
  end

  it "converts every case of GetHTMLPage2, a capital run and a digit" do
    {
      "get-html-page2" => "GetHtmlPage2",
      "get_html_page2" => "GetHtmlPage2",
      "getHTMLPage2"   => "GetHTMLPage2",
      "GetHTMLPage2"   => "GetHTMLPage2",
      "GET_HTML_PAGE2" => "GetHtmlPage2",
      "Get HTML Page2" => "GetHTMLPage2",
      "Get HTML page2" => "GetHTMLPage2",
      "GETHTMLPAGE2"   => "Gethtmlpage2",
      "gethtmlpage2"   => "Gethtmlpage2",
    }.each { |text, expected| text.wording.pascal.should eq expected }
  end

  it "converts a word, an ID, digits and stray separators" do
    {
      ""                => "",
      "a"               => "A",
      "A"               => "A",
      "Id"              => "Id",
      "ID"              => "Id",
      "OrderV2"         => "OrderV2",
      "Line2Item"       => "Line2Item",
      "-order-"         => "Order",
      "order--line"     => "OrderLine",
      "order_line-item" => "OrderLineItem",
      "order  line"     => "OrderLine",
    }.each { |text, expected| text.wording.pascal.should eq expected }
  end

  it "keeps a capital run's capitals" do
    "HTMLPage".wording.pascal.should eq "HTMLPage"
  end

  it "converts the names lang/ discusses" do
    {
      "GetUsers"   => "GetUsers",
      "apiUrl"     => "ApiUrl",
      "apiURL"     => "ApiURL",
      "uiData"     => "UiData",
      "UIData"     => "UIData",
      "XMLParser"  => "XMLParser",
      "OrderV2"    => "OrderV2",
      "Sale Order" => "SaleOrder",
    }.each { |text, expected| text.wording.pascal.should eq expected }
  end

  it "converts baked's names" do
    {
      "ConfigureSwaggerUIOptions" => "ConfigureSwaggerUIOptions",
      "CreatingALayer"            => "CreatingALayer",
      "MethodsOfAClass"           => "MethodsOfAClass",
      "CustomMySQL57Dialect"      => "CustomMySQL57Dialect",
      "CustomPostgreSQL83Dialect" => "CustomPostgreSQL83Dialect",
      "GetCSharpFriendlyFullName" => "GetCSharpFriendlyFullName",
      "I18nDescriptor"            => "I18nDescriptor",
      "INHibernateLogger"         => "INHibernateLogger",
      "SQLiteConfiguration"       => "SQLiteConfiguration",
      "Int32"                     => "Int32",
      "ToBase64Url"               => "ToBase64Url",
      "ToUtf8String"              => "ToUtf8String",
      "LayerXConfigurationA"      => "LayerXConfigurationA",
    }.each { |text, expected| text.wording.pascal.should eq expected }
  end

  it "converts Humanizer's samples" do
    {
      "SomeWords"                     => "SomeWords",
      "SOME words TOGETHER"           => "SOMEWordsTOGETHER",
      "customer_first_name goes here" => "CustomerFirstNameGoesHere",
      " customer__first--name"        => "CustomerFirstName",
      "_customer-first-name"          => "CustomerFirstName",
      "CUStomer"                      => "CUStomer",
      "Some wordsTo be Underscored"   => "SomeWordsToBeUnderscored",
      "title case"                    => "TitleCase",
    }.each { |text, expected| text.wording.pascal.should eq expected }
  end
end
