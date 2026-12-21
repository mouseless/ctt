require "./spec_helper"

describe "Ctt::Wording#sentence" do
  it "converts every case of OrderLine" do
    {
      "order-line" => "Order line",
      "order_line" => "Order line",
      "orderLine"  => "Order line",
      "OrderLine"  => "Order line",
      "ORDER_LINE" => "Order line",
      "Order Line" => "Order line",
      "Order line" => "Order line",
      "ORDERLINE"  => "Orderline",
      "orderline"  => "Orderline",
    }.each { |text, expected| text.wording.sentence.should eq expected }
  end

  it "converts every case of GetHTMLPage2, a capital run and a digit" do
    {
      "get-html-page2" => "Get html page2",
      "get_html_page2" => "Get html page2",
      "getHTMLPage2"   => "Get HTML page2",
      "GetHTMLPage2"   => "Get HTML page2",
      "GET_HTML_PAGE2" => "Get html page2",
      "Get HTML Page2" => "Get HTML page2",
      "Get HTML page2" => "Get HTML page2",
      "GETHTMLPAGE2"   => "Gethtmlpage2",
      "gethtmlpage2"   => "Gethtmlpage2",
    }.each { |text, expected| text.wording.sentence.should eq expected }
  end

  it "converts a word, an ID, digits and stray separators" do
    {
      ""                => "",
      "a"               => "A",
      "A"               => "A",
      "Id"              => "Id",
      "ID"              => "Id",
      "OrderV2"         => "Order v2",
      "Line2Item"       => "Line2 item",
      "-order-"         => "Order",
      "order--line"     => "Order line",
      "order_line-item" => "Order line item",
      "order  line"     => "Order line",
    }.each { |text, expected| text.wording.sentence.should eq expected }
  end

  it "converts the names lang/ discusses" do
    {
      "GetUsers"        => "Get users",
      "apiUrl"          => "Api url",
      "apiURL"          => "Api URL",
      "uiData"          => "Ui data",
      "UIData"          => "UI data",
      "XMLParser"       => "XML parser",
      "OrderV2"         => "Order v2",
      "Sale Order"      => "Sale order",
      "getHTTPResponse" => "Get HTTP response",
      "UserIDs"         => "User IDs",
    }.each { |text, expected| text.wording.sentence.should eq expected }
  end

  it "converts baked's names" do
    {
      "ConfigureSwaggerUIOptions" => "Configure swagger UI options",
      "CreatingALayer"            => "Creating a layer",
      "MethodsOfAClass"           => "Methods of a class",
      "CustomMySQL57Dialect"      => "Custom my SQL57 dialect",
      "CustomPostgreSQL83Dialect" => "Custom postgre SQL83 dialect",
      "GetCSharpFriendlyFullName" => "Get c sharp friendly full name",
      "I18nDescriptor"            => "I18n descriptor",
      "INHibernateLogger"         => "IN hibernate logger",
      "SQLiteConfiguration"       => "SQ lite configuration",
      "Int32"                     => "Int32",
      "ToBase64Url"               => "To base64 url",
      "ToUtf8String"              => "To utf8 string",
      "LayerXConfigurationA"      => "Layer x configuration a",
    }.each { |text, expected| text.wording.sentence.should eq expected }
  end

  it "converts Humanizer's samples" do
    {
      "SomeWords"                     => "Some words",
      "SOME words TOGETHER"           => "SOME words TOGETHER",
      "customer_first_name goes here" => "Customer first name goes here",
      " customer__first--name"        => "Customer first name",
      "_customer-first-name"          => "Customer first name",
      "CUStomer"                      => "CU stomer",
      "Some wordsTo be Underscored"   => "Some words to be underscored",
      "title case"                    => "Title case",
    }.each { |text, expected| text.wording.sentence.should eq expected }
  end
end
