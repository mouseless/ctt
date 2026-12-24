require "spec"
require "../src/ctt_prepare"

describe Ctt::Imports::Heap do
  it "sizes a tree of any length" do
    heap = Ctt::Imports::Heap.new(Int32::MAX)

    heap.bytes.should eq(Int32::MAX.to_u64 * 64)
  end
end
