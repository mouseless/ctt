require "spec"
require "../src/ctt_parse"

describe Ctt::Sheets::NameMemo do
  it "answers the same name twice from one lookup" do
    memo = Ctt::Sheets::NameMemo(String?, 64).new
    name = "base-type"
    looked = 0

    2.times { memo.fetch(name) { looked += 1; "baseType" }.should eq("baseType") }
    looked.should eq(1)
  end

  it "keeps a nil answer" do
    memo = Ctt::Sheets::NameMemo(String?, 64).new
    looked = 0

    2.times { memo.fetch("missing") { looked += 1; nil }.should be_nil }
    looked.should eq(1)
  end

  it "looks up an equal name held in another string again" do
    memo = Ctt::Sheets::NameMemo(Int32, 64).new
    first = String.build { |text| text << "na" << "me" }
    second = String.build { |text| text << "na" << "me" }

    memo.fetch(first) { 1 }.should eq(1)
    memo.fetch(second) { 2 }.should eq(2)
    memo.fetch(second) { 3 }.should eq(2)
  end

  it "answers many names right" do
    memo = Ctt::Sheets::NameMemo(Int32, 64).new
    names = (0...200).map(&.to_s)

    3.times { names.each_with_index { |name, at| memo.fetch(name) { at }.should eq(at) } }
  end
end

describe Ctt::Sheets::Naming do
  it "gives one id to every spelling of a name, again and again" do
    2.times do
      "baseType".naming.id.should eq("base-type".naming.id)
      String.build { |text| text << "base" << "Type" }.naming.id.should eq("base-type".naming.id)
      "baseType".naming.id.should_not eq("base".naming.id)
    end
  end
end
