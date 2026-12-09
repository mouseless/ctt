require "./token_nonterminals"
require "./registered_parser"

module Ctt::Parsing
  class ValueParser
    include RegisteredParser
    include TokenNonterminals

    LITERALS = {
      "true"                    => Syntax::ValueKind::Boolean,
      "false"                   => Syntax::ValueKind::Boolean,
      Syntax::Value::WORD_NONE  => Syntax::ValueKind::None,
      Syntax::Value::WORD_EMPTY => Syntax::ValueKind::Empty,
    }

    @own_calls : Hash(String, Proc(Token, Syntax::Value))

    def initialize(@parsers : ParserRegistry)
      @own_calls = {
        Functions::Select::NAME    => ->(name : Token) { @parsers.select.parse(name) },
        Functions::Attr::NAME      => ->(name : Token) { parse_attr(name) },
        Syntax::Value::WORD_JSON   => ->(name : Token) { parse_json(name) },
        Functions::Move::NAME      => ->(name : Token) { parse_move(name) },
        Functions::Var::NAME       => ->(name : Token) { parse_var(name) },
        Functions::SourceVar::NAME => ->(name : Token) { parse_var(name) },
      }
    end

    def parse : Syntax::Value
      token = cursor.current
      unbuilt(token)
      return parse_call if call_ahead?

      item = read_item
      cursor.refuse_spaced_paren(token.text) if token.kind.name?

      item
    end

    private def unbuilt(token : Token) : Nil
      raise BracketListError.new(token.position) if token.kind.left_bracket?

      raise BareJsonError.new(token.position) if token.kind.json?
      return unless token.kind.name?
      return unless call_ahead? && !Functions.built?(token.text) && !@own_calls.has_key?(token.text)

      unless Functions::DESIGNED.includes?(token.text)
        raise UnknownFunctionError.new(token.position, token.text, Functions::DESIGNED)
      end

      raise Diagnostics::NotSupportedError.new(token.position, "#{token.text}()")
    end

    private def parse_call : Syntax::Value
      name = cursor.advance
      @own_calls[name.text]?.try { |parse| return parse.call(name) }

      function = Functions[name.text]
      arguments = cursor.parenthesized(name.text) do
        at = -1
        cursor.current.kind.right_paren? ? [] of Syntax::Value : cursor.separated do
          at += 1
          refuse_count if function.is_a?(Functions::Nth) && at == Functions::Nth::POSITION
          next parse_argument(function) unless function.is_a?(Functions::Insert) && at == Functions::Insert::POSITION

          parse_position { parse_argument(function) }
        end
      end

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, arguments)
    end

    private def refuse_count : Nil
      token = cursor.current
      return unless token.kind.number? || token.kind.text?
      return if token.kind.number? && token.text.to_i?.try(&.>= 1)

      raise ExpectedError.new(token.position, COUNTED, cursor.describe(token))
    end

    private def parse_attr(name : Token) : Syntax::Value
      function = Functions[name.text]
      from = [] of Syntax::Value
      arguments = cursor.parenthesized(name.text) do
        attribute = @parsers.token.attribute_name(@parsers.token.name)
        read = [Syntax::Value.new(Syntax::ValueKind::Name, attribute.text, attribute.position)]
        if cursor.word?(Syntax::Value::OF)
          cursor.advance
          from << parse_argument(function)
        end

        read << parse_argument(function) if cursor.accept?(TokenKind::Comma)

        read
      end

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, arguments, from: from)
    end

    private def parse_json(name : Token) : Syntax::Value
      cursor.parenthesized(name.text) do
        if cursor.current.kind.json?
          Syntax::Value.new(Syntax::ValueKind::Json, json_text(name, cursor.advance), name.position)
        else
          Syntax::Value.new(Syntax::ValueKind::Json, name.text, name.position, [parse])
        end
      end
    end

    private def json_text(name : Token, text : Token) : String
      return JSON.parse(text.text).to_json unless text.text.blank?

      raise Diagnostics::InvalidJsonError.new(name.position, "unexpected token ')'")
    rescue error : JSON::ParseException
      message = error.message.to_s
      if found = NumberRangeError::IN_JSON.match(message)
        column = text.position.column + error.column_number - 1
        raise NumberRangeError.new(text.position.copy_with(column: column), found[1])
      end

      raise Diagnostics::InvalidJsonError.new(name.position, message)
    end

    private def parse_var(name : Token) : Syntax::Value
      arguments = cursor.parenthesized(name.text) do
        custom = cursor.expect(TokenKind::CustomAttribute, "a custom attribute")

        [Syntax::Value.new(Syntax::ValueKind::Name, custom.text, custom.position)]
      end

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, arguments)
    end

    private def parse_argument(function : Functions::Function) : Syntax::Value
      token = cursor.current
      return parse_item if function.is_a?(Functions::Remove) && token.kind.hash?

      list = function.as?(Functions::ListFunction)
      if call_ahead? && Functions::EDITING.includes?(token.text) && !(list && list.calls.includes?(token.text))
        alone = list ? StandAloneError::LIST : StandAloneError::CALL
        raise StandAloneError.new(token.position, "#{token.text}()", alone)
      end
      if list && call_ahead? && !list.calls.includes?(token.text) && Functions::DESIGNED.includes?(token.text)
        raise StandAloneError.new(token.position, "#{token.text}()")
      end

      value = parse
      if list
        raise StandAloneError.new(value.position, value.text) if value.kind.none? || value.kind.empty? || value.auto?
      elsif value.auto?
        raise StandAloneError.new(value.position, value.text, StandAloneError::CALL)
      end

      value
    end

    POSITIONED = "first, last, after(), before() or a number"
    COUNTED    = "a whole number from 1"

    private def parse_move(name : Token) : Syntax::Value
      arguments = cursor.parenthesized(name.text) do
        item = parse_item
        cursor.expect(TokenKind::Comma)

        [item, parse_position { parse_item }]
      end

      Syntax::Value.new(Syntax::ValueKind::Call, name.text, name.position, arguments)
    end

    private def parse_item : Syntax::Value
      return parse unless cursor.current.kind.hash?

      marker = cursor.advance
      id = @parsers.token.attached_name(marker)
      text = Selectors::IdSelector.text(id.text, id.exact)

      Syntax::Value.new(Syntax::ValueKind::Name, text, marker.position, exact: id.exact)
    end

    private def parse_position(& : -> Syntax::Value) : Syntax::Value
      token = cursor.current
      if token.kind.number?
        raise ExpectedError.new(token.position, COUNTED, cursor.describe(token)) unless token.text.to_i?.try(&.>= 1)

        return parse
      end
      raise ExpectedError.new(token.position, POSITIONED, cursor.describe(token)) unless token.kind.name?

      if call_ahead? && Functions::Positioning::NEIGHBOURS.includes?(token.text)
        word = cursor.advance
        neighbour = cursor.parenthesized(word.text) { [yield] }

        return Syntax::Value.new(Syntax::ValueKind::Call, word.text, word.position, neighbour)
      end
      unless Functions::Positioning::WORDS.includes?(token.text)
        raise ExpectedError.new(token.position, POSITIONED, cursor.describe(token))
      end

      word = cursor.advance
      Syntax::Value.new(Syntax::ValueKind::Name, word.text, word.position)
    end

    private def call_ahead? : Bool
      cursor.current.kind.name? && cursor.attached?(TokenKind::LeftParen, 1)
    end
  end
end
