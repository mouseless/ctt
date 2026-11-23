module Ctt::Parsing
  # The small nonterminals, tokens only, that several parsers read: `<path>`,
  # `<tree-name>`, `<file-kind>` and `<suffix>`, an order with `!default`. A
  # parser including it has a `cursor`; `OrderText` reads an order's text.
  module TokenNonterminals
    SOURCE     = "source"
    TARGET     = "target"
    TREE_NAMES = [SOURCE, TARGET]

    SCHEMA     = "schema"
    TREE       = "tree"
    FILE_KINDS = [SCHEMA, TREE]

    # `"./base"`
    private def read_path : Token
      @parsers.token.string("a path in quotes")
    end

    # `<item>`
    private def read_item : Syntax::Value
      token = cursor.current
      kind = case token.kind
             when .text?   then Syntax::ValueKind::Text
             when .number? then Syntax::ValueKind::Number
             when .name?   then ValueParser::LITERALS[token.text]? || Syntax::ValueKind::Name
             else               raise ExpectedError.new(token.position, "a value", cursor.describe(token))
             end

      cursor.advance

      Syntax::Value.new(kind, token.text, token.position)
    end

    private def read_tree_name : Token
      read_word(TREE_NAMES)
    end

    private def read_file_kind : Token
      read_word(FILE_KINDS)
    end

    # `<suffix>`: `!default` or `!optional`, then an order, each optional;
    # the two markers as where they stand, for their parser to place.
    private def read_suffix : {Syntax::OrderSpec?, Position?, Position?}
      order = nil.as(Syntax::OrderSpec?)
      default = nil.as(Position?)
      optional = nil.as(Position?)
      while cursor.current.kind.order?
        token = cursor.advance
        case token.text.strip
        when OrderText::KEYWORD_DEFAULT
          if order
            recovery.keeping { raise DefaultAfterOrderError.new(token.position) }
          else
            default = token.position
          end
        when OrderText::KEYWORD_OPTIONAL
          if order
            recovery.keeping { raise OptionalAfterOrderError.new(token.position) }
          else
            optional = token.position
          end
        else
          raise SecondOrderError.new(token.position) if order

          order = OrderText.parse(token.text, token.position.copy_with(column: token.position.column + 1))
          raise MissingOrderError.new(token.position) unless order
        end
      end

      {order, default, optional}
    end

    # `other`: what else the place takes, last in the message's list.
    private def read_word(words : Array(String), other : String? = nil) : Token
      word = @parsers.token.name
      unless words.includes?(word.text)
        quoted = words.map { |text| "'#{text}'" }
        other.try { |also| quoted << also }
        listed = quoted.size > 1 ? "#{quoted[...-1].join(", ")} or #{quoted.last}" : quoted.first

        raise ExpectedError.new(word.position, listed, "'#{word.text}'")
      end

      word
    end
  end
end
