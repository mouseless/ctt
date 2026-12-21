require "./registered_parser"

module Ctt::Parsing
  class SubtypeSelectorParser
    include RegisteredParser

    ATTR        = "attr"
    SOURCE_TYPE = "source-type"

    LOGICAL_SELECTORS = {
      Selectors::IsSelector::NAME => ->(position : Position, selectors : Array(Syntax::Selector)) do
        Selectors::IsSelector.new(position, selectors).as(Selectors::LogicalSelector)
      end,
      Selectors::NotSelector::NAME => ->(position : Position, selectors : Array(Syntax::Selector)) do
        Selectors::NotSelector.new(position, selectors).as(Selectors::LogicalSelector)
      end,
      Selectors::HasSelector::NAME => ->(position : Position, selectors : Array(Syntax::Selector)) do
        Selectors::HasSelector.new(position, selectors).as(Selectors::LogicalSelector)
      end,
      Selectors::IsSelector::NAME_SOURCE => ->(position : Position, selectors : Array(Syntax::Selector)) do
        Selectors::IsSelector.new(position, selectors, sourced: true).as(Selectors::LogicalSelector)
      end,
      Selectors::NotSelector::NAME_SOURCE => ->(position : Position, selectors : Array(Syntax::Selector)) do
        Selectors::NotSelector.new(position, selectors, sourced: true).as(Selectors::LogicalSelector)
      end,
      Selectors::HasSelector::NAME_SOURCE => ->(position : Position, selectors : Array(Syntax::Selector)) do
        Selectors::HasSelector.new(position, selectors, sourced: true).as(Selectors::LogicalSelector)
      end,
    }

    FAMILIES = {
      Selectors::FamilySelector::NAME => ->(name : String, position : Position, long : Bool) do
        Selectors::FamilySelector.new(name, position, long).as(Selectors::MemberSelector)
      end,
      Selectors::SourceFamilySelector::NAME => ->(name : String, position : Position, long : Bool) do
        Selectors::SourceFamilySelector.new(name, position, long).as(Selectors::MemberSelector)
      end,
    }
    CALLED = [ATTR, SOURCE_TYPE, Selectors::RelSelector::NAME] + FAMILIES.keys +
             Selectors::PositionSelector::COUNTED.to_a +
             Selectors::ItemsSelector::NAMES.keys + LOGICAL_SELECTORS.keys
    BARE = Selectors::PositionSelector::NAMES.to_a +
           [Selectors::RootSelector::NAME, Selectors::ScopeSelector::NAME]
    PSEUDO_EXTENSIONS = CALLED.map { |name| ":#{name}()" } + BARE.map { |name| ":#{name}" }

    def start? : Bool
      kind = cursor.current.kind

      kind.colon? || kind.hash? || kind.dot? || kind.dot_dot? || kind.left_bracket? || family_start?
    end

    def family_start?(offset : Int32 = 0) : Bool
      cursor.peek(offset).kind.star? && cursor.attached?(TokenKind::Name, offset + 1)
    end

    def parse : Selectors::SimpleSelector
      marker = cursor.advance
      return @parsers.attribute_selector.parse(marker) if marker.kind.left_bracket?
      return parse_family(marker, marker, FAMILIES[Selectors::FamilySelector::NAME]) if marker.kind.star?
      if marker.kind.colon? && family_start?
        return parse_family(marker, cursor.advance, FAMILIES[Selectors::SourceFamilySelector::NAME])
      end
      if marker.kind.colon? && cursor.attached?(TokenKind::Star)
        cursor.advance

        return Selectors::AnySourceSelector.new(marker.position)
      end

      if marker.kind.hash? && cursor.attached?(TokenKind::LeftParen)
        value = cursor.parenthesized(Selectors::ComputedIdSelector::TEXT) { @parsers.value.parse }

        return Selectors::ComputedIdSelector.new(marker.position, value)
      end

      name = @parsers.token.attached_name(marker)
      @parsers.token.attribute_name(name) if marker.kind.dot?
      return Selectors::RelSelector.new(name.text, marker.position) if marker.kind.dot_dot?
      return parse_pseudo_extension(marker, name) if marker.kind.colon?
      return Selectors::IdSelector.new(name.text, marker.position, name.exact) if marker.kind.hash?
      return Selectors::ExtensionSelector.new(name.text, marker.position) unless cursor.attached?(TokenKind::LeftParen)

      simple_selectors = cursor.parenthesized(name.text) { parse_subtype_selectors }

      Selectors::AttributeNodeSelector.new(
        name.text,
        marker.position,
        simple_selectors,
        Selectors::AttributeNodeSelector::Form::Call,
      )
    end

    def parse_subtype_selectors : Array(Selectors::SimpleSelector)
      simple_selectors = [] of Selectors::SimpleSelector
      while start?
        simple_selectors << parse
      end

      simple_selectors
    end

    private def parse_pseudo_extension(marker : Token, name : Token) : Selectors::SimpleSelector
      if cursor.attached?(TokenKind::LeftParen)
        return parse_source_type(marker) if name.text == SOURCE_TYPE
        FAMILIES[name.text]?.try { |family| return parse_long_family(marker, name, family) }
        return parse_counted(marker, name) if name.text.in?(Selectors::PositionSelector::COUNTED)
        Selectors::ItemsSelector::NAMES[name.text]?.try { |items| return parse_items(marker, name, items) }
        LOGICAL_SELECTORS[name.text]?.try { |logical| return parse_logical(marker, name, logical) }
        return parse_rel(marker) if name.text == Selectors::RelSelector::NAME
        refuse_pseudo_extension(marker, name) unless name.text == ATTR

        cursor.advance

        return @parsers.attribute_selector.parse(marker, TokenKind::RightParen)
      end
      if name.text.in?(Selectors::PositionSelector::NAMES)
        return Selectors::PositionSelector.named(name.text, marker.position)
      end
      return Selectors::RootSelector.new(name.text, marker.position) if name.text == Selectors::RootSelector::NAME
      return Selectors::ScopeSelector.new(marker.position) if name.text == Selectors::ScopeSelector::NAME

      Selectors::TypeSelector.new(name.text, marker.position, pseudo: true)
    end

    def self.bare_typo?(name : String) : Bool
      reach = name.size < 6 ? 1 : 2

      BARE.any? { |bare| Levenshtein.distance(name, bare) <= reach }
    end

    private def refuse_pseudo_extension(marker : Token, name : Token) : NoReturn
      raise UnknownPseudoExtensionError.new(marker.position, ":#{name.text}()", PSEUDO_EXTENSIONS)
    end

    private def parse_logical(
      marker : Token,
      name : Token,
      logical : Position, Array(Syntax::Selector) -> Selectors::LogicalSelector,
    ) : Selectors::SimpleSelector
      selectors = cursor.parenthesized(name.text) { @parsers.selector_list.parse_list }
      parsed = logical.call(marker.position, selectors)
      return parsed unless parsed.paths?

      selectors.each do |selector|
        part = selector.compounds.last.pseudo_node || next
        recovery.keeping { raise PathEndError.new(part.position, ":#{name.text}()") }
      end

      parsed
    end

    private def parse_counted(marker : Token, name : Token) : Selectors::SimpleSelector
      count, of = cursor.parenthesized(name.text) do
        number = cursor.expect(TokenKind::Number, "a position's number")
        unless number.text.to_i?.try(&.>= 1)
          recovery.keeping { raise PositionFromOneError.new(number.position, name.text, number.text) }
        end
        if cursor.word?(Selectors::PositionSelector::OF)
          cursor.advance
          listed = @parsers.selector_list.parse_list
        end

        {number.text.to_i? || 0, listed}
      end

      Selectors::PositionSelector.counted(name.text, marker.position, count, of)
    end

    private def parse_items(
      marker : Token,
      name : Token,
      items : Position, Syntax::Value, Array(Selectors::SimpleSelector) -> Selectors::ItemsSelector,
    ) : Selectors::SimpleSelector
      list, simple_selectors = cursor.parenthesized(name.text) do
        value = @parsers.value.parse
        cursor.expect(TokenKind::Comma) unless cursor.current.kind.right_paren?
        refuse_path(name)
        tested = parse_subtype_selectors
        refuse_path(name)
        raise ExpectedError.new(cursor.current.position, AFTER_LIST, cursor.describe(cursor.current)) if tested.empty?

        {value, tested}
      end

      items.call(marker.position, list, simple_selectors)
    end

    private def refuse_path(name : Token) : Nil
      return unless cursor.current.kind.in?(PATH_STARTS)

      raise ItemsShapeError.new(cursor.current.position, name.text)
    end

    AFTER_LIST  = "a selector after the list"
    PATH_STARTS = {
      TokenKind::Name, TokenKind::Star, TokenKind::Greater, TokenKind::Arrow, TokenKind::Tilde, TokenKind::DoubleColon,
    }

    private def parse_rel(marker : Token) : Selectors::SimpleSelector
      name = cursor.parenthesized(Selectors::RelSelector::NAME) { @parsers.token.attribute_name(cursor.advance) }

      Selectors::RelSelector.new(name.text, marker.position, long: true)
    end

    private def parse_family(
      marker : Token,
      star : Token,
      family : String, Position, Bool -> Selectors::MemberSelector,
    ) : Selectors::SimpleSelector
      family.call(@parsers.token.attached_name(star).text, marker.position, false)
    end

    private def parse_long_family(
      marker : Token,
      name : Token,
      family : String, Position, Bool -> Selectors::MemberSelector,
    ) : Selectors::SimpleSelector
      named = cursor.parenthesized(name.text) { cursor.expect(TokenKind::Name, "a family's name") }

      family.call(named.text, marker.position, true)
    end

    private def parse_source_type(marker : Token) : Selectors::SimpleSelector
      type = cursor.parenthesized(SOURCE_TYPE) do
        next if cursor.accept?(TokenKind::Star)

        cursor.expect(TokenKind::Name, "a node type's name")
      end
      return Selectors::AnySourceSelector.new(marker.position, long: true) unless type

      Selectors::TypeSelector.new(type.text, marker.position, pseudo: true, long: true)
    end
  end
end
