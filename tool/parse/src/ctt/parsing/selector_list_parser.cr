require "./registered_parser"

module Ctt::Parsing
  class SelectorListParser
    include RegisteredParser

    COMBINATORS = {
      TokenKind::Greater => ->(_position : Position) { Syntax::Child.new.as(Syntax::Combinator) },
      TokenKind::Arrow   => ->(position : Position) { Syntax::Cross.new(position).as(Syntax::Combinator) },
      TokenKind::Tilde   => ->(position : Position) { Syntax::Sibling.new(position).as(Syntax::Combinator) },
    }

    @custom_places = false

    def parse : Array(Syntax::Selector)
      @custom_places = false
      parse_list
    end

    def parse_list : Array(Syntax::Selector)
      cursor.separated { parse_complex_selector }
    end

    private def parse_complex_selector : Syntax::Selector
      start = cursor.index
      first = cursor.accept?(TokenKind::Greater) ? Syntax::Child.new : Syntax::Descendant.new
      compounds = [parse_compound_selector(first)]
      loop do
        current = cursor.current
        if combinator = COMBINATORS[current.kind]?
          if current.kind.arrow? && compounds.last.pseudo_node.nil? && compounds.last.ampersand.nil?
            recovery.keeping { raise ExpectedPseudoNodeError.new(current.position) }
          end

          cursor.advance
          compounds << parse_compound_selector(combinator.call(current.position))
        elsif current.spaced && compound_start?
          compounds << parse_compound_selector(Syntax::Descendant.new)
        else
          break
        end
      end

      recovery.keeping do
        compounds.compact_map(&.ampersand).skip(1).first?.try { |second| raise DoubleAmpersandError.new(second) }
      end

      Syntax::Selector.new(compounds, cursor.text_since(start))
    end

    private def parse_compound_selector(combinator : Syntax::Combinator) : Syntax::Compound
      start = cursor.current
      type = type_selector_start? ? cursor.advance : nil
      at_ampersand = type ? cursor.attached?(TokenKind::Ampersand) : cursor.current.kind.ampersand?
      ampersand = cursor.advance.position if at_ampersand
      if ampersand && !type && cursor.attached?(TokenKind::Name)
        raise TypeAfterAmpersandError.new(cursor.current.position, cursor.current.text)
      end

      simple_selectors = [] of Selectors::SimpleSelector
      simple_selectors << type_selector(type) if type && type.kind.name?
      while @parsers.subtype_selector.start?
        break if cursor.current.spaced && (type || ampersand || !simple_selectors.empty?)

        simple_selectors << @parsers.subtype_selector.parse
      end

      alone = type.nil? && !ampersand && simple_selectors.empty?
      pseudo_node = parse_pseudo_node if cursor.current.kind.double_colon? && (alone || !cursor.current.spaced)
      if alone && pseudo_node.nil?
        raise ExpectedError.new(start.position, "a selector", cursor.describe(start))
      end

      Syntax::Compound.new(simple_selectors, start.position, pseudo_node, combinator, ampersand)
    end

    private def type_selector(type : Token) : Selectors::SimpleSelector
      return Selectors::RootSelector.new(type.text, type.position) if type.keyword == Schemas::Schema::ROOT_NAME

      Selectors::TypeSelector.new(type.text, type.position)
    end

    private def parse_pseudo_node : Syntax::PseudoNode
      marker = cursor.advance
      custom = cursor.attached?(TokenKind::CustomAttribute)
      if custom && !@custom_places
        raise ExpectedError.new(cursor.current.position, "an attribute's name after '::'", "'#{cursor.current.text}'")
      end

      name = custom ? cursor.advance : @parsers.token.attribute_name(@parsers.token.attached_name(marker))
      return Syntax::PseudoNode.new(name.text, marker.position) unless cursor.attached?(TokenKind::LeftParen)

      kept = cursor.parenthesized(name.text) { @parsers.subtype_selector.parse_subtype_selectors }

      Syntax::PseudoNode.new(name.text, marker.position, kept)
    end

    private def compound_start? : Bool
      type_selector_start? || @parsers.subtype_selector.start? ||
        cursor.current.kind.double_colon? || cursor.current.kind.ampersand?
    end

    private def type_selector_start? : Bool
      cursor.current.kind.name? || (cursor.current.kind.star? && !@parsers.subtype_selector.family_start?)
    end
  end
end
