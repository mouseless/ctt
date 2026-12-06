require "./spec_helper"

describe "Ctt::Wording#kebab" do
  it "keeps a plural acronym one word" do
    "UserIDs".wording.kebab.should eq "user-ids"
    "imageURLs".wording.kebab.should eq "image-urls"
  end

  it "converts every case of OrderLine" do
    {
      "order-line" => "order-line",
      "order_line" => "order-line",
      "orderLine"  => "order-line",
      "OrderLine"  => "order-line",
      "ORDER_LINE" => "order-line",
      "Order Line" => "order-line",
      "Order line" => "order-line",
      "ORDERLINE"  => "orderline",
      "orderline"  => "orderline",
    }.each { |text, expected| text.wording.kebab.should eq expected }
  end

  it "converts every case of GetHTMLPage2, a capital run and a digit" do
    {
      "get-html-page2" => "get-html-page2",
      "get_html_page2" => "get-html-page2",
      "getHTMLPage2"   => "get-html-page2",
      "GetHTMLPage2"   => "get-html-page2",
      "GET_HTML_PAGE2" => "get-html-page2",
      "Get HTML Page2" => "get-html-page2",
      "Get HTML page2" => "get-html-page2",
      "GETHTMLPAGE2"   => "gethtmlpage2",
      "gethtmlpage2"   => "gethtmlpage2",
    }.each { |text, expected| text.wording.kebab.should eq expected }
  end

  it "converts a word, an ID, digits and stray separators" do
    {
      ""                => "",
      "a"               => "a",
      "A"               => "a",
      "Id"              => "id",
      "ID"              => "id",
      "OrderV2"         => "order-v2",
      "Line2Item"       => "line2-item",
      "-order-"         => "order",
      "order--line"     => "order-line",
      "order_line-item" => "order-line-item",
      "order  line"     => "order-line",
    }.each { |text, expected| text.wording.kebab.should eq expected }
  end

  it "converts the names lang/ discusses" do
    {
      "GetUsers"   => "get-users",
      "apiUrl"     => "api-url",
      "apiURL"     => "api-url",
      "uiData"     => "ui-data",
      "UIData"     => "ui-data",
      "XMLParser"  => "xml-parser",
      "OrderV2"    => "order-v2",
      "Sale Order" => "sale-order",
    }.each { |text, expected| text.wording.kebab.should eq expected }
  end

  it "converts baked's names" do
    {
      "ConfigureSwaggerUIOptions" => "configure-swagger-ui-options",
      "CreatingALayer"            => "creating-a-layer",
      "MethodsOfAClass"           => "methods-of-a-class",
      "CustomMySQL57Dialect"      => "custom-my-sql57-dialect",
      "CustomPostgreSQL83Dialect" => "custom-postgre-sql83-dialect",
      "GetCSharpFriendlyFullName" => "get-c-sharp-friendly-full-name",
      "I18nDescriptor"            => "i18n-descriptor",
      "INHibernateLogger"         => "in-hibernate-logger",
      "SQLiteConfiguration"       => "sq-lite-configuration",
      "Int32"                     => "int32",
      "ToBase64Url"               => "to-base64-url",
      "ToUtf8String"              => "to-utf8-string",
      "LayerXConfigurationA"      => "layer-x-configuration-a",
    }.each { |text, expected| text.wording.kebab.should eq expected }
  end

  it "converts Humanizer's samples" do
    {
      "SomeWords"                     => "some-words",
      "SOME words TOGETHER"           => "some-words-together",
      "customer_first_name goes here" => "customer-first-name-goes-here",
      "SomeForeignWordsLikeÄgyptenÑu" => "some-foreign-words-like-ägypten-ñu",
      " customer__first--name"        => "customer-first-name",
      "_customer-first-name"          => "customer-first-name",
      "CUStomer"                      => "cu-stomer",
      "Some wordsTo be Underscored"   => "some-words-to-be-underscored",
      "title case"                    => "title-case",
    }.each { |text, expected| text.wording.kebab.should eq expected }
  end
end
