require "./spec_helper"

describe "Ctt::Wording#constant" do
  it "converts every case of OrderLine" do
    {
      "order-line" => "ORDER_LINE",
      "order_line" => "ORDER_LINE",
      "orderLine"  => "ORDER_LINE",
      "OrderLine"  => "ORDER_LINE",
      "ORDER_LINE" => "ORDER_LINE",
      "Order Line" => "ORDER_LINE",
      "Order line" => "ORDER_LINE",
      "ORDERLINE"  => "ORDERLINE",
      "orderline"  => "ORDERLINE",
    }.each { |text, expected| text.wording.constant.should eq expected }
  end

  it "converts every case of GetHTMLPage2, a capital run and a digit" do
    {
      "get-html-page2" => "GET_HTML_PAGE2",
      "get_html_page2" => "GET_HTML_PAGE2",
      "getHTMLPage2"   => "GET_HTML_PAGE2",
      "GetHTMLPage2"   => "GET_HTML_PAGE2",
      "GET_HTML_PAGE2" => "GET_HTML_PAGE2",
      "Get HTML Page2" => "GET_HTML_PAGE2",
      "Get HTML page2" => "GET_HTML_PAGE2",
      "GETHTMLPAGE2"   => "GETHTMLPAGE2",
      "gethtmlpage2"   => "GETHTMLPAGE2",
    }.each { |text, expected| text.wording.constant.should eq expected }
  end

  it "converts a word, an ID, digits and stray separators" do
    {
      ""                => "",
      "a"               => "A",
      "A"               => "A",
      "Id"              => "ID",
      "ID"              => "ID",
      "OrderV2"         => "ORDER_V2",
      "Line2Item"       => "LINE2_ITEM",
      "-order-"         => "ORDER",
      "order--line"     => "ORDER_LINE",
      "order_line-item" => "ORDER_LINE_ITEM",
      "order  line"     => "ORDER_LINE",
    }.each { |text, expected| text.wording.constant.should eq expected }
  end

  it "converts the names lang/ discusses" do
    {
      "GetUsers"   => "GET_USERS",
      "apiUrl"     => "API_URL",
      "apiURL"     => "API_URL",
      "uiData"     => "UI_DATA",
      "UIData"     => "UI_DATA",
      "XMLParser"  => "XML_PARSER",
      "OrderV2"    => "ORDER_V2",
      "Sale Order" => "SALE_ORDER",
    }.each { |text, expected| text.wording.constant.should eq expected }
  end

  it "converts baked's names" do
    {
      "ConfigureSwaggerUIOptions" => "CONFIGURE_SWAGGER_UI_OPTIONS",
      "CreatingALayer"            => "CREATING_A_LAYER",
      "MethodsOfAClass"           => "METHODS_OF_A_CLASS",
      "CustomMySQL57Dialect"      => "CUSTOM_MY_SQL57_DIALECT",
      "CustomPostgreSQL83Dialect" => "CUSTOM_POSTGRE_SQL83_DIALECT",
      "GetCSharpFriendlyFullName" => "GET_C_SHARP_FRIENDLY_FULL_NAME",
      "I18nDescriptor"            => "I18N_DESCRIPTOR",
      "INHibernateLogger"         => "IN_HIBERNATE_LOGGER",
      "SQLiteConfiguration"       => "SQ_LITE_CONFIGURATION",
      "Int32"                     => "INT32",
      "ToBase64Url"               => "TO_BASE64_URL",
      "ToUtf8String"              => "TO_UTF8_STRING",
      "LayerXConfigurationA"      => "LAYER_X_CONFIGURATION_A",
    }.each { |text, expected| text.wording.constant.should eq expected }
  end

  it "converts Humanizer's samples" do
    {
      "SomeWords"                     => "SOME_WORDS",
      "SOME words TOGETHER"           => "SOME_WORDS_TOGETHER",
      "customer_first_name goes here" => "CUSTOMER_FIRST_NAME_GOES_HERE",
      " customer__first--name"        => "CUSTOMER_FIRST_NAME",
      "_customer-first-name"          => "CUSTOMER_FIRST_NAME",
      "CUStomer"                      => "CU_STOMER",
      "Some wordsTo be Underscored"   => "SOME_WORDS_TO_BE_UNDERSCORED",
      "title case"                    => "TITLE_CASE",
    }.each { |text, expected| text.wording.constant.should eq expected }
  end
end
