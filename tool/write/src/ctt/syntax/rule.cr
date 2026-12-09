module Ctt::Syntax
  struct Rule
    def reaches?(node : Trees::Node) : Bool
      tries_node_type?(node) && declarations.any? { |syntax| node.node_type.attribute_key(syntax.property) }
    end

    def tries_node_type?(node : Trees::Node) : Bool
      selectors.any? do |selector|
        types = selector.compounds.last.simple_selectors.select(Selectors::TypeSelector)
        types.reject(&.pseudo?).all?(&.matches?(node))
      end
    end
  end
end
