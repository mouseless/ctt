require "./spec_helper"

describe "Ctt::Wording#snake" do
  it "converts every case of OrderLine" do
    {
      "order-line" => "order_line",
      "order_line" => "order_line",
      "orderLine"  => "order_line",
      "OrderLine"  => "order_line",
      "ORDER_LINE" => "order_line",
      "Order Line" => "order_line",
      "Order line" => "order_line",
      "ORDERLINE"  => "orderline",
      "orderline"  => "orderline",
    }.each { |text, expected| text.wording.snake.should eq expected }
  end

  it "converts every case of GetHTMLPage2, a capital run and a digit" do
    {
      "get-html-page2" => "get_html_page2",
      "get_html_page2" => "get_html_page2",
      "getHTMLPage2"   => "get_html_page2",
      "GetHTMLPage2"   => "get_html_page2",
      "GET_HTML_PAGE2" => "get_html_page2",
      "Get HTML Page2" => "get_html_page2",
      "Get HTML page2" => "get_html_page2",
      "GETHTMLPAGE2"   => "gethtmlpage2",
      "gethtmlpage2"   => "gethtmlpage2",
    }.each { |text, expected| text.wording.snake.should eq expected }
  end

  it "converts a word, an ID, digits and stray separators" do
    {
      ""                => "",
      "a"               => "a",
      "A"               => "a",
      "Id"              => "id",
      "ID"              => "id",
      "OrderV2"         => "order_v2",
      "Line2Item"       => "line2_item",
      "-order-"         => "order",
      "order--line"     => "order_line",
      "order_line-item" => "order_line_item",
      "order  line"     => "order_line",
    }.each { |text, expected| text.wording.snake.should eq expected }
  end

  it "converts the names lang/ discusses" do
    {
      "GetUsers"   => "get_users",
      "apiUrl"     => "api_url",
      "apiURL"     => "api_url",
      "uiData"     => "ui_data",
      "UIData"     => "ui_data",
      "XMLParser"  => "xml_parser",
      "OrderV2"    => "order_v2",
      "Sale Order" => "sale_order",
    }.each { |text, expected| text.wording.snake.should eq expected }
  end

  it "converts baked's names" do
    {
      "ConfigureSwaggerUIOptions" => "configure_swagger_ui_options",
      "CreatingALayer"            => "creating_a_layer",
      "MethodsOfAClass"           => "methods_of_a_class",
      "CustomMySQL57Dialect"      => "custom_my_sql57_dialect",
      "CustomPostgreSQL83Dialect" => "custom_postgre_sql83_dialect",
      "GetCSharpFriendlyFullName" => "get_c_sharp_friendly_full_name",
      "I18nDescriptor"            => "i18n_descriptor",
      "INHibernateLogger"         => "in_hibernate_logger",
      "SQLiteConfiguration"       => "sq_lite_configuration",
      "Int32"                     => "int32",
      "ToBase64Url"               => "to_base64_url",
      "ToUtf8String"              => "to_utf8_string",
      "LayerXConfigurationA"      => "layer_x_configuration_a",
    }.each { |text, expected| text.wording.snake.should eq expected }
  end

  it "converts Humanizer's samples" do
    {
      "SomeWords"                     => "some_words",
      "SOME words TOGETHER"           => "some_words_together",
      "customer_first_name goes here" => "customer_first_name_goes_here",
      "SomeForeignWordsLikeÄgyptenÑu" => "some_foreign_words_like_ägypten_ñu",
      " customer__first--name"        => "customer_first_name",
      "_customer-first-name"          => "customer_first_name",
      "CUStomer"                      => "cu_stomer",
      "Some wordsTo be Underscored"   => "some_words_to_be_underscored",
      "title case"                    => "title_case",
    }.each { |text, expected| text.wording.snake.should eq expected }
  end
end
