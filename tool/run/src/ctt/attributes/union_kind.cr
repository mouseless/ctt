module Ctt::Attributes
  abstract struct UnionKind
    struct Mixed < UnionKind
      def take_slot(
        declaration : Extensions::ValueSlotDeclaration, node : Trees::Node, attribute : Attribute,
        state : Transforming::RunState,
      ) : Nil
        key = attribute.key
        state.history.start_attribute(node, declaration.name)
        held = node.values[key]?
        if held.is_a?(Trees::Node)
          CrossLinks::Roles.new(node, declaration, state).release([held]) { state.tree.remove([held]) }
        elsif held
          node.delete(key)
        end
        node.take_slot(key, declaration.slot.not_nil!)
        state.history.record(node, declaration, Transforming::Action::Add, slot: true)
      end

      def holds_slot?(node : Trees::Node, attribute : Attribute, slot : Int32) : Bool
        return false unless node.slot(attribute.key) == slot

        node.free_slot(attribute.key)

        true
      end
    end

    struct Extension < UnionKind
      def unbuilt(at : Position | String, node : Trees::Node, attribute : Attribute, place : Int32? = nil) : Error?
        MissingNodeTypeError.new(at, node, attribute.key.naming.kebab, place)
      end
    end

    def unbuilt(at : Position | String, node : Trees::Node, attribute : Attribute, place : Int32? = nil) : Error?
    end

    def take_slot(
      declaration : Extensions::ValueSlotDeclaration, node : Trees::Node, attribute : Attribute,
      state : Transforming::RunState,
    ) : Nil
    end

    def holds_slot?(node : Trees::Node, attribute : Attribute, slot : Int32) : Bool
      true
    end
  end
end
