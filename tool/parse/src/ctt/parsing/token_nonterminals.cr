module Ctt::Parsing
  module TokenNonterminals
    TREE_SOURCE = "source"
    TREE_TARGET = "target"
    TREE_NAMES  = [TREE_SOURCE, TREE_TARGET]

    FILE_SCHEMA = "schema"
    FILE_TREE   = "tree"
    FILE_KINDS  = [FILE_SCHEMA, FILE_TREE]

    private def read_path : Token
      @parsers.token.string("a path in quotes")
    end

    private def read_item : Syntax::Value
      token = @parsers.token.number_in_range(cursor.current)
      kind = case token.kind
             when .text?   then Syntax::ValueKind::Text
             when .number? then Syntax::ValueKind::Number
             when .name?   then ValueParser::LITERALS[token.keyword]? || Syntax::ValueKind::Name
             else               raise ExpectedError.new(token.position, "a value", cursor.describe(token))
             end

      cursor.advance

      Syntax::Value.new(kind, token.text, token.position, exact: token.exact)
    end

    private def read_tree_name : Token
      read_word(TREE_NAMES)
    end

    private def read_file_kind : Token
      read_word(FILE_KINDS)
    end

    private def read_suffix : {Syntax::OrderSpec?, Position?, Position?}
      order = nil.as(Syntax::OrderSpec?)
      default = nil.as(Position?)
      optional = nil.as(Position?)
      while cursor.current.kind.order?
        token = cursor.advance
        case token.text.strip
        when OrderSyntax::KEYWORD_DEFAULT
          if order
            recovery.keeping { raise DefaultAfterOrderError.new(token.position) }
          elsif default
            recovery.keeping { raise DefaultTwiceError.new(token.position) }
          else
            default = token.position
          end
        when OrderSyntax::KEYWORD_OPTIONAL
          if order
            recovery.keeping { raise OptionalAfterOrderError.new(token.position) }
          else
            optional = token.position
          end
        else
          raise SecondOrderError.new(token.position) if order

          order = parse_order(token.text, token.position.copy_with(column: token.position.column + 1))
          raise MissingOrderError.new(token.position) unless order
        end
      end

      {order, default, optional}
    end

    private def read_word(
      words : Array(String),
      other : String? = nil,
    ) : Token
      word = @parsers.token.name
      unless words.includes?(word.text)
        quoted = words.map { |text| "'#{text}'" }
        other.try { |also| quoted << also }
        listed = Ctt::Wording.listed(quoted, "or")

        raise ExpectedError.new(word.position, listed, "'#{word.text}'")
      end

      word
    end

    private def parse_order(text : String, start : Position) : Syntax::OrderSpec?
      words = [] of Syntax::OrderWord
      order_offset = nil.as(Int32?)
      anchor = nil.as(String?)
      global = false
      text.scan(OrderSyntax::PATTERN_WORD) do |match|
        word = match[0]
        position = start.copy_with(column: start.column + match.begin)
        raise OffsetLastError.new(position) if order_offset

        found = word.match(OrderSyntax::PATTERN_OFFSET)
        if word == OrderSyntax::KEYWORD_GLOBAL && words.empty? && !global
          global = true
        elsif found && (found[1]? || found[2]?)
          anchor = found[1]?
          raise GlobalAnchorError.new(position) if global && anchor.nil?

          order_offset = order_offset(word, found, global, position)
        else
          raise GlobalAnchorError.new(position) if global
          raise OrderNamesError.new(position) if words.size == 2

          words << Syntax::OrderWord.new(word, position)
        end
      end
      return nil if words.empty? && !global && order_offset.nil?
      raise GlobalAnchorError.new(start) if global && order_offset.nil?

      Syntax::OrderSpec.new(global, words, order_offset, start, global ? anchor : nil)
    end

    private def order_offset(word : String, found : Regex::MatchData, global : Bool, position : Position) : Int32
      anchors = global ? Layers::Matrix::ANCHOR_OFFSETS_GLOBAL : Layers::Matrix::ANCHOR_OFFSETS
      anchor = found[1]?.try { |name| anchors[name] } || 0_i64
      digits = found[2]?
      amount = digits.try do |text|
        text.lchop('+').lchop('-').size > OrderSyntax::OFFSET_DIGITS ? nil : text.to_i64?
      end
      if digits && amount.nil?
        raise OrderOutOfBoundsError.new(position, word, global, !digits.starts_with?('-'))
      end

      offset = amount || 0_i64
      within = (found[1]?.try { |name| Layers::Matrix::ANCHOR_OFFSETS[name] } || 0_i64) + offset
      raise OrderOutOfBoundsError.new(position, word, global, within > 0) unless Layers::Matrix::OFFSETS.includes?(within)

      (anchor + offset).to_i32
    end
  end
end
