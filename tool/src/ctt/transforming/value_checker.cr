module Ctt::Transforming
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

    # A value as a message names what it gives: `a string`, `a hash entry`.
    def self.describe(value : Syntax::Value) : String
      return "a hash entry" if value.kind.entry?

      Domain::Naming.article(LITERALS[value.kind]? || value.kind.to_s.downcase)
    end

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

    def self.given(declaration : Syntax::Declaration) : JSON::Any
      values = declaration.values
      return entries(values) if values.first.kind.entry?

      values = values.first.args if values.first.kind.call?
      return values.first.to_json_any if values.size == 1

      JSON::Any.new(values.map(&.to_json_any))
    end

    # `empty`: the attribute type's empty value, `[]` for any list, `{}` for
    # a hash or JSON; a boolean or a union has none.
    def self.empty(node_type : Domain::NodeType, field : String, declaration : Syntax::Declaration) : JSON::Any
      return JSON::Any.new({} of String => JSON::Any) if node_type.hash?(field)
      return JSON::Any.new([] of JSON::Any) if node_type.items.has_key?(field)

      types = (node_type.types[field]? || [] of String) - [JSON_NULL]
      return JSON::Any.new({} of String => JSON::Any) if types.empty?

      empty = EMPTY[types.first]? if types.size == 1
      type = types.size == 1 ? types.first : UNION
      empty || raise NoEmptyValueError.new(declaration.value.position, declaration.property, type)
    end

    # Whether a call gives the value, alone or in an entry, read on each node
    # when its step runs.
    def self.computed?(declaration : Syntax::Declaration) : Bool
      declaration.values.any? do |value|
        Functions.value?(value) || (value.kind.entry? && value.args.any? { |part| Functions.value?(part) })
      end
    end

    # A hash's entries, by key, in the order written.
    private def self.entries(values : Array(Syntax::Value)) : JSON::Any
      JSON::Any.new(values.to_h { |entry| {entry.args.first.text, entry.args.last.to_json_any} })
    end

    # Each of a field's values against the schema's `type`, or its items'
    # for a list: `none` anywhere, since it clears, and a number for an
    # integer only when it's whole.
    def self.check(declaration : Syntax::Declaration, types : Array(String)) : Nil
      declaration.values.each { |value| check(declaration, value, types) }
    end

    # A hash takes entries, each value of its entries' type, a call's
    # checked as a call, or `none`, `empty` or a call giving a hash alone.
    def self.check_entries(
      declaration : Syntax::Declaration,
      types : Array(String),
      node_type : Domain::NodeType?,
      schema : Domain::Schema?,
    ) : Nil
      declaration.values.each do |value|
        if value.kind.entry?
          value.args.each { |part| Functions.check_value(part, node_type, schema) if part.kind.call? }

          next check(declaration, value.args.last, types)
        end
        next if value.kind.null? || value.kind.empty? || Functions.value?(value)

        given = LITERALS[value.kind]?.try { |type| Domain::Naming.article(type) } || value.to_s
        raise EntriesExpectedError.new(value.position, declaration.property, given)
      end
    end

    # One value against the types; a call's is the function's to check, and
    # an entry goes only to a hash.
    def self.check(declaration : Syntax::Declaration, value : Syntax::Value, types : Array(String)) : Nil
      return if value.kind.null?
      if value.kind.entry?
        raise TypeMismatchError.new(value.position, declaration.property, types - [JSON_NULL], describe(value))
      end

      given = LITERALS[value.kind]? || return
      return if types.includes?(given)

      integer = given == LITERALS[Syntax::ValueKind::Number] && types.includes?(JSON_INTEGER)
      return if integer && value.to_json_any.raw.is_a?(Int)

      shown = integer ? value.text : Domain::Naming.article(given)

      raise TypeMismatchError.new(value.position, declaration.property, types - [JSON_NULL], shown)
    end
  end
end
