require "./spec_helper"

describe "Ctt::Wording#upper" do
  it "converts every case of OrderLine" do
    {
      "order-line" => "ORDER-LINE",
      "order_line" => "ORDER_LINE",
      "orderLine"  => "ORDERLINE",
      "OrderLine"  => "ORDERLINE",
      "ORDER_LINE" => "ORDER_LINE",
      "Order Line" => "ORDER LINE",
      "Order line" => "ORDER LINE",
      "ORDERLINE"  => "ORDERLINE",
      "orderline"  => "ORDERLINE",
    }.each { |text, expected| text.wording.upper.should eq expected }
  end

  it "converts every case of GetHTMLPage2, a capital run and a digit" do
    {
      "get-html-page2" => "GET-HTML-PAGE2",
      "get_html_page2" => "GET_HTML_PAGE2",
      "getHTMLPage2"   => "GETHTMLPAGE2",
      "GetHTMLPage2"   => "GETHTMLPAGE2",
      "GET_HTML_PAGE2" => "GET_HTML_PAGE2",
      "Get HTML Page2" => "GET HTML PAGE2",
      "Get HTML page2" => "GET HTML PAGE2",
      "GETHTMLPAGE2"   => "GETHTMLPAGE2",
      "gethtmlpage2"   => "GETHTMLPAGE2",
    }.each { |text, expected| text.wording.upper.should eq expected }
  end

  it "converts a word, an ID, digits and stray separators" do
    {
      ""                => "",
      "a"               => "A",
      "A"               => "A",
      "Id"              => "ID",
      "ID"              => "ID",
      "OrderV2"         => "ORDERV2",
      "Line2Item"       => "LINE2ITEM",
      "-order-"         => "-ORDER-",
      "order--line"     => "ORDER--LINE",
      "order_line-item" => "ORDER_LINE-ITEM",
      "order  line"     => "ORDER  LINE",
    }.each { |text, expected| text.wording.upper.should eq expected }
  end

  it "converts the names lang/ discusses" do
    {
      "GetUsers"   => "GETUSERS",
      "get-users"  => "GET-USERS",
      "apiUrl"     => "APIURL",
      "apiURL"     => "APIURL",
      "uiData"     => "UIDATA",
      "UIData"     => "UIDATA",
      "XMLParser"  => "XMLPARSER",
      "OrderV2"    => "ORDERV2",
      "Sale Order" => "SALE ORDER",
    }.each { |text, expected| text.wording.upper.should eq expected }
  end

  it "converts baked's names" do
    {
      "ConfigureSwaggerUIOptions" => "CONFIGURESWAGGERUIOPTIONS",
      "CreatingALayer"            => "CREATINGALAYER",
      "MethodsOfAClass"           => "METHODSOFACLASS",
      "CustomMySQL57Dialect"      => "CUSTOMMYSQL57DIALECT",
      "CustomPostgreSQL83Dialect" => "CUSTOMPOSTGRESQL83DIALECT",
      "GetCSharpFriendlyFullName" => "GETCSHARPFRIENDLYFULLNAME",
      "I18nDescriptor"            => "I18NDESCRIPTOR",
      "INHibernateLogger"         => "INHIBERNATELOGGER",
      "SQLiteConfiguration"       => "SQLITECONFIGURATION",
      "Int32"                     => "INT32",
      "ToBase64Url"               => "TOBASE64URL",
      "ToUtf8String"              => "TOUTF8STRING",
      "LayerXConfigurationA"      => "LAYERXCONFIGURATIONA",
    }.each { |text, expected| text.wording.upper.should eq expected }
  end

  it "converts Humanizer's samples" do
    {
      "SomeWords"                     => "SOMEWORDS",
      "SOME words TOGETHER"           => "SOME WORDS TOGETHER",
      "customer_first_name goes here" => "CUSTOMER_FIRST_NAME GOES HERE",
      " customer__first--name"        => " CUSTOMER__FIRST--NAME",
      "_customer-first-name"          => "_CUSTOMER-FIRST-NAME",
      "CUStomer"                      => "CUSTOMER",
      "Some wordsTo be Underscored"   => "SOME WORDSTO BE UNDERSCORED",
      "title case"                    => "TITLE CASE",
    }.each { |text, expected| text.wording.upper.should eq expected }
  end
end
