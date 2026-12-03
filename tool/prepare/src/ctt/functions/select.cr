module Ctt::Functions
  struct Select
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.selectors.each { |selector| checking.selectors.check_selector(selector, checking.node_type, selecting: true) }
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      endings = call.selectors.map { |selector| Ending.new(selector) }
      givens = endings.map(&.given(checking.selectors))
      values = givens.compact_map(&.values)
      node = givens.compact_map(&.node).first?
      shape = endings.all?(&.entries?) ? GivenShape::Entry : GivenShape::List

      Given.new(node, values.empty? ? nil : values.flatten.uniq, shape, givens.any?(&.either))
    end

    def arguments : Range(Int32, Int32)
      0..0
    end
  end
end
