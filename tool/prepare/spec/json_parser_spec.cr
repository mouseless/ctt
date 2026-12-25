require "spec"
require "../src/ctt_prepare"

JSON_TAKEN = [
  "null", " true ", "\t[ false\r\n]\n", "{}", "[]", "[[], {}]", "{ \"a\" : 1 , \"b\":[1,2] }", "{\"a\":1,\"a\":2}",
  "0", "-0", "-12", "9223372036854775807", "-9223372036854775808", "0.5", "-1.25e3", "1E-2", "1e+2", "0e1",
  "\"\"", "\"é ş 😀\"", "\"a\\\"b\\\\\"", "\"\\u0041\\ud83d\\ude00\\n\\/\"", "{\"\\u0061b\":\"c\"}", "\"\u007f\"",
  "[" * 512 + "]" * 512,
]
JSON_REFUSED = [
  "", " ", "[", "{", "]", "[1,]", "[,1]", "[1 2]", "{\"a\"}", "{\"a\":}", "{\"a\":1,}", "{a:1}", "{\"a\" 1}", "1 2",
  "tru", "nul", "truex", "01", "-", "-01", "1.", ".5", "1.e3", "1e", "1e+", "+1", "9223372036854775808", "\"a", "\"a\\",
  "\"a\\\"", "\"\\x\"", "\"\\u12\"", "\"a\nb\"", "\"a\0b\"", "1\0", "[1]\0[2]", "'a'", "[" * 513 + "]" * 513,
]

describe Ctt::Imports::JsonParser do
  it "reads what the stock parser reads" do
    JSON_TAKEN.each do |text|
      actual = Ctt::Imports::JsonParser.new(text).read

      actual.json_any.should eq(JSON.parse(text)), "reading #{text}"
    end
  end

  it "fails as the stock parser fails" do
    JSON_REFUSED.each do |text|
      expected = expect_raises(JSON::ParseException) { JSON.parse(text) }
      actual = expect_raises(JSON::ParseException) { Ctt::Imports::JsonParser.new(text).read }

      actual.message.should eq(expected.message), "reading #{text}"
    end
  end
end
