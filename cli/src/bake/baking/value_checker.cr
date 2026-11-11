module Bake::Baking
  # A declaration's values: checked against the attribute's type, and
  # turned into the JSON a step gives.
  module ValueChecker
    # A value that gives an attribute its default, or marks a mark.
    AUTO = "auto"

    JSON_NULL    = "null"
    JSON_INTEGER = "integer"

    # Each JSON type's empty value; a boolean has none, nor a union of types.
    EMPTY = {
      "string"  => JSON::Any.new(""),
      "number"  => JSON::Any.new(0_i64),
      "integer" => JSON::Any.new(0_i64),
    }
    UNION = "union"

    LITERALS = {
      Syntax::ValueKind::Text    => "string",
      Syntax::ValueKind::Number  => "number",
      Syntax::ValueKind::Boolean => "boolean",
    }

    # A bare name in a list is text left unquoted, as `auto` stands alone.
    def self.check_names(declaration : Syntax::Declaration) : Nil
      declaration.values.skip(1).each do |value|
        raise UnquotedTextError.new(value.position, value.text) if value.kind.name?
      end
    end

    # Whether a value is `auto`; any other bare name is text left unquoted.
    def self.auto?(value : Syntax::Value) : Bool
      return false unless value.kind.name?
      raise UnquotedTextError.new(value.position, value.text) unless value.text == AUTO

      true
    end

    # What a declaration gives: its value, or several as a list; a call's
    # arguments, for the step to run.
    def self.given(declaration : Syntax::Declaration) : JSON::Any
      values = declaration.values
      values = values.first.args if values.first.kind.call?
      return values.first.to_json_any if values.size == 1

      JSON::Any.new(values.map(&.to_json_any))
    end

    # `empty`: the attribute type's empty value, `[]` for any list, `{}` for
    # JSON; a boolean or a union has none.
    def self.empty(kind : Domain::Kind, field : String, declaration : Syntax::Declaration) : JSON::Any
      return JSON::Any.new([] of JSON::Any) if kind.items.has_key?(field)
      types = (kind.types[field]? || [] of String) - [JSON_NULL]
      return JSON::Any.new({} of String => JSON::Any) if types.empty?

      empty = EMPTY[types.first]? if types.size == 1
      empty || raise NoEmptyValueError.new(declaration.value.position, declaration.property, types.size == 1 ? types.first : UNION)
    end

    # Each of a field's values against the schema's `type`, or its items'
    # for a list: `none` anywhere, since it clears, and a number for an
    # integer only when it's whole.
    def self.check(declaration : Syntax::Declaration, types : Array(String)) : Nil
      declaration.values.each do |value|
        value.kind.call? ? value.args.each { |arg| check_argument(declaration, arg, types) } : check(declaration, value, types)
      end
    end

    # A call's value: a bare name is text left unquoted.
    private def self.check_argument(declaration : Syntax::Declaration, value : Syntax::Value, types : Array(String)) : Nil
      raise UnquotedTextError.new(value.position, value.text) if value.kind.name?

      check(declaration, value, types)
    end

    private def self.check(declaration : Syntax::Declaration, value : Syntax::Value, types : Array(String)) : Nil
      return if value.kind.null?

      given = LITERALS[value.kind]? || return
      return if types.includes?(given)

      integer = given == LITERALS[Syntax::ValueKind::Number] && types.includes?(JSON_INTEGER)
      return if integer && value.to_json_any.raw.is_a?(Int)

      shown = integer ? value.text : Domain::Naming.article(given)

      raise TypeMismatchError.new(value.position, declaration.property, types - [JSON_NULL], shown)
    end
  end
end
