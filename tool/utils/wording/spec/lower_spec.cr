require "./spec_helper"

describe "Ctt::Wording#lower" do
  it "converts every case of OrderLine" do
    {
      "order-line" => "order-line",
      "order_line" => "order_line",
      "orderLine"  => "orderline",
      "OrderLine"  => "orderline",
      "ORDER_LINE" => "order_line",
      "Order Line" => "order line",
      "Order line" => "order line",
      "ORDERLINE"  => "orderline",
      "orderline"  => "orderline",
    }.each { |text, expected| text.wording.lower.should eq expected }
  end

  it "converts every case of GetHTMLPage2, a capital run and a digit" do
    {
      "get-html-page2" => "get-html-page2",
      "get_html_page2" => "get_html_page2",
      "getHTMLPage2"   => "gethtmlpage2",
      "GetHTMLPage2"   => "gethtmlpage2",
      "GET_HTML_PAGE2" => "get_html_page2",
      "Get HTML Page2" => "get html page2",
      "Get HTML page2" => "get html page2",
      "GETHTMLPAGE2"   => "gethtmlpage2",
      "gethtmlpage2"   => "gethtmlpage2",
    }.each { |text, expected| text.wording.lower.should eq expected }
  end

  it "converts a word, an ID, digits and stray separators" do
    {
      ""                => "",
      "a"               => "a",
      "A"               => "a",
      "Id"              => "id",
      "ID"              => "id",
      "OrderV2"         => "orderv2",
      "Line2Item"       => "line2item",
      "-order-"         => "-order-",
      "order--line"     => "order--line",
      "order_line-item" => "order_line-item",
      "order  line"     => "order  line",
    }.each { |text, expected| text.wording.lower.should eq expected }
  end

  it "converts the names lang/ discusses" do
    {
      "GetUsers"   => "getusers",
      "apiUrl"     => "apiurl",
      "apiURL"     => "apiurl",
      "uiData"     => "uidata",
      "UIData"     => "uidata",
      "XMLParser"  => "xmlparser",
      "OrderV2"    => "orderv2",
      "Sale Order" => "sale order",
    }.each { |text, expected| text.wording.lower.should eq expected }
  end

  it "converts baked's names" do
    {
      "ConfigureSwaggerUIOptions" => "configureswaggeruioptions",
      "CreatingALayer"            => "creatingalayer",
      "MethodsOfAClass"           => "methodsofaclass",
      "CustomMySQL57Dialect"      => "custommysql57dialect",
      "CustomPostgreSQL83Dialect" => "custompostgresql83dialect",
      "GetCSharpFriendlyFullName" => "getcsharpfriendlyfullname",
      "I18nDescriptor"            => "i18ndescriptor",
      "INHibernateLogger"         => "inhibernatelogger",
      "SQLiteConfiguration"       => "sqliteconfiguration",
      "Int32"                     => "int32",
      "ToBase64Url"               => "tobase64url",
      "ToUtf8String"              => "toutf8string",
      "LayerXConfigurationA"      => "layerxconfigurationa",
    }.each { |text, expected| text.wording.lower.should eq expected }
  end

  it "converts Humanizer's samples" do
    {
      "SomeWords"                     => "somewords",
      "SOME words TOGETHER"           => "some words together",
      "customer_first_name goes here" => "customer_first_name goes here",
      " customer__first--name"        => " customer__first--name",
      "_customer-first-name"          => "_customer-first-name",
      "CUStomer"                      => "customer",
      "Some wordsTo be Underscored"   => "some wordsto be underscored",
      "title case"                    => "title case",
    }.each { |text, expected| text.wording.lower.should eq expected }
  end
end
