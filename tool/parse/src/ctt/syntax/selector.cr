module Ctt::Syntax
  record Selector, compounds : Array(Compound), text : String do
    CONTENT = "content"

    def computed? : Bool
      compounds.any?(&.computed?)
    end

    def nested_in(parent : Selector) : Selector
      parent = parent.undefaulted
      if index = compounds.index(&.ampersand)
        placed = parent.placed_at(compounds[index])

        return Selector.new(compounds[0...index] + placed + compounds[index + 1..], written_at(index, parent))
      end
      return Selector.new(parent.compounds + compounds, "#{parent.text} #{text}") unless opens_on_attribute?

      held = parent.compounds.last.copy_with(pseudo_node: compounds.first.pseudo_node)

      Selector.new(parent.compounds[0...-1] + [held] + compounds[1..], "#{parent.text}#{text}")
    end

    def scoped : Selector
      return self unless compounds.any?(&.scoping?)

      Selector.new(compounds.map(&.at_top), text)
    end

    def at_top : Selector
      index = compounds.index(&.ampersand) || return self
      at = compounds[index]
      root = Selectors::RootSelector.new(Selectors::RootSelector::NAME, at.ampersand.not_nil!)
      placed = compounds.dup
      placed[index] = at.copy_with(simple_selectors: [root] + at.simple_selectors, ampersand: nil)

      Selector.new(placed, text)
    end

    private def written_at(index : Int32, parent : Selector) : String
      at = text.index('&').not_nil!
      typed = compounds[index].simple_selectors.select do |simple_selector|
        simple_selector.is_a?(Selectors::TypeSelector) && !simple_selector.pseudo?
      end.join(&.to_s)
      before = text[0...at]
      last = parent.compounds.last.to_s
      unless !typed.empty? && before.ends_with?(typed) && parent.text.ends_with?(last)
        return text.sub('&', parent.text)
      end

      own = last == "*" ? "" : last
      "#{before.rchop(typed)}#{parent.text.rchop(last)}#{typed}#{own}#{text[at + 1..]}"
    end

    private def opens_on_attribute? : Bool
      first = compounds.first

      first.simple_selectors.empty? && first.combinator.is_a?(Descendant) && !first.pseudo_node.nil?
    end

    def undefaulted : Selector
      return self unless compounds.any? { |compound| compound.simple_selectors.any? { |simple| simple.as?(Selectors::ItemSelector).try(&.default) } }

      Selector.new(compounds.map(&.undefaulted), text)
    end

    def holding(attribute : String, block : Position, default : Bool = false) : Selector
      place = compounds.last.pseudo_node
      return held_at(place, block, default) if place && attribute == CONTENT

      last = compounds.last.copy_with(pseudo_node: PseudoNode.new(attribute, compounds.last.position))
      held = Compound.new(
        [Selectors::ItemSelector.new(block, default)] of Selectors::SimpleSelector,
        last.position,
        combinator: Child.new,
      )

      Selector.new(compounds[0...-1] + [last, held], "#{text}::#{attribute} > *")
    end

    private def held_at(place : PseudoNode, block : Position, default : Bool) : Selector
      held = Compound.new(
        [Selectors::ItemSelector.new(block, default)] of Selectors::SimpleSelector,
        compounds.last.position,
        combinator: Child.new,
      )

      Selector.new(compounds + [held], "#{text} > *")
    end

    protected def placed_at(at : Compound) : Array(Compound)
      types, rest = at.simple_selectors.partition do |simple_selector|
        simple_selector.is_a?(Selectors::TypeSelector) && !simple_selector.pseudo?
      end

      last = compounds.last
      merged = last.copy_with(
        simple_selectors: types + last.simple_selectors + rest,
        pseudo_node: at.pseudo_node || last.pseudo_node,
      )
      placed = compounds[0...-1] + [merged]
      placed[0] = placed[0].copy_with(combinator: at.combinator)

      placed
    end
  end
end
