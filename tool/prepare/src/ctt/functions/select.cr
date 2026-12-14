module Ctt::Functions
  struct Select
    def check(call : Declarations::Value, checking : Checking) : Nil
      target_side = !checking.read_tree.nil? || checking.target_side
      call.selectors.each do |selector|
        checking.selectors.check_selector(
          selector,
          checking.node_type,
          selecting: true,
          item: checking.item,
          target_side: target_side,
          content: Content.new.given(call, checking),
        )
      end
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      endings = call.selectors.map { |selector| Ending.new(selector) }
      givens = endings.map(&.given(checking.selectors))
      values = givens.compact_map(&.values)
      node = givens.compact_map(&.node).first?
      shape = endings.all?(&.entries?) ? GivenShape::Entry : GivenShape::List
      or_node = givens.compact_map(&.or_node).first?

      Given.new(node, values.empty? ? nil : values.flatten.uniq, shape, givens.any?(&.either), or_node: or_node)
    end

    def arguments : Range(Int32, Int32)
      0..0
    end
  end
end
