module Ctt::Syntax
  struct Rule
    def reaches?(node : Trees::Node) : Bool
      tries_node_type?(node) && declarations.any? { |declaration| node.node_type.attribute_key(declaration.property) }
    end

    def tries_node_type?(node : Trees::Node) : Bool
      selectors.any? do |selector|
        selector.compounds.last.simple_selectors.select(Selectors::TypeSelector).reject(&.pseudo?).all?(&.matches?(node))
      end
    end
  end
end
