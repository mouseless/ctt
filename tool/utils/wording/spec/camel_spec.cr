require "./spec_helper"

describe "Ctt::Wording#camel" do
  it "converts every case of OrderLine" do
    {
      "order-line" => "orderLine",
      "order_line" => "orderLine",
      "orderLine"  => "orderLine",
      "OrderLine"  => "orderLine",
      "ORDER_LINE" => "orderLine",
      "Order Line" => "orderLine",
      "Order line" => "orderLine",
      "ORDERLINE"  => "orderline",
      "orderline"  => "orderline",
    }.each { |text, expected| text.wording.camel.should eq expected }
  end

  it "converts every case of GetHTMLPage2, a capital run and a digit" do
    {
      "get-html-page2" => "getHtmlPage2",
      "get_html_page2" => "getHtmlPage2",
      "getHTMLPage2"   => "getHTMLPage2",
      "GetHTMLPage2"   => "getHTMLPage2",
      "GET_HTML_PAGE2" => "getHtmlPage2",
      "Get HTML Page2" => "getHTMLPage2",
      "Get HTML page2" => "getHTMLPage2",
      "GETHTMLPAGE2"   => "gethtmlpage2",
      "gethtmlpage2"   => "gethtmlpage2",
    }.each { |text, expected| text.wording.camel.should eq expected }
  end

  it "converts a word, an ID, digits and stray separators" do
    {
      ""                => "",
      "a"               => "a",
      "A"               => "a",
      "Id"              => "id",
      "ID"              => "id",
      "OrderV2"         => "orderV2",
      "Line2Item"       => "line2Item",
      "-order-"         => "order",
      "order--line"     => "orderLine",
      "order_line-item" => "orderLineItem",
      "order  line"     => "orderLine",
    }.each { |text, expected| text.wording.camel.should eq expected }
  end

  it "keeps a capital run's capitals but as the first word" do
    "HTMLPage".wording.camel.should eq "htmlPage"
  end

  it "converts the names lang/ discusses" do
    {
      "GetUsers"   => "getUsers",
      "apiUrl"     => "apiUrl",
      "apiURL"     => "apiURL",
      "uiData"     => "uiData",
      "UIData"     => "uiData",
      "XMLParser"  => "xmlParser",
      "OrderV2"    => "orderV2",
      "Sale Order" => "saleOrder",
    }.each { |text, expected| text.wording.camel.should eq expected }
  end

  it "converts baked's names" do
    {
      "ConfigureSwaggerUIOptions" => "configureSwaggerUIOptions",
      "CreatingALayer"            => "creatingALayer",
      "MethodsOfAClass"           => "methodsOfAClass",
      "CustomMySQL57Dialect"      => "customMySQL57Dialect",
      "CustomPostgreSQL83Dialect" => "customPostgreSQL83Dialect",
      "GetCSharpFriendlyFullName" => "getCSharpFriendlyFullName",
      "I18nDescriptor"            => "i18nDescriptor",
      "INHibernateLogger"         => "inHibernateLogger",
      "SQLiteConfiguration"       => "sqLiteConfiguration",
      "Int32"                     => "int32",
      "ToBase64Url"               => "toBase64Url",
      "ToUtf8String"              => "toUtf8String",
      "LayerXConfigurationA"      => "layerXConfigurationA",
    }.each { |text, expected| text.wording.camel.should eq expected }
  end

  it "converts Humanizer's samples" do
    {
      "SomeWords"                     => "someWords",
      "SOME words TOGETHER"           => "someWordsTOGETHER",
      "customer_first_name goes here" => "customerFirstNameGoesHere",
      " customer__first--name"        => "customerFirstName",
      "_customer-first-name"          => "customerFirstName",
      "CUStomer"                      => "cuStomer",
      "Some wordsTo be Underscored"   => "someWordsToBeUnderscored",
      "title case"                    => "titleCase",
    }.each { |text, expected| text.wording.camel.should eq expected }
  end
end
