module Ctt::Transforming
  # A declaration's values: checked against the attribute's type, and
  # turned into the JSON a step gives.
  module ValueChecker
    # A value that gives an attribute its default, or marks a mark.
    AUTO = "auto"

    # Each JSON type's empty value; a boolean has none, nor a union of types.
    EMPTY = {
      Domain::Schema::STRING_TYPE  => JSON::Any.new(""),
      Domain::Schema::NUMBER_TYPE  => JSON::Any.new(0_i64),
      Domain::Schema::INTEGER_TYPE => JSON::Any.new(0_i64),
    }

    UNION = "union"

    LITERALS = {
      Syntax::ValueKind::Text    => Domain::Schema::STRING_TYPE,
      Syntax::ValueKind::Number  => Domain::Schema::NUMBER_TYPE,
      Syntax::ValueKind::Boolean => Domain::Schema::BOOLEAN_TYPE,
    }

    # A value as a message names what it gives: `a string`, `a hash entry`.
    def self.describe(value : Syntax::Value) : String
      return "a hash entry" if value.kind.entry?

      Domain::Naming.article(LITERALS[value.kind]? || value.kind.to_s.downcase)
    end

    # A bare name in a list is text left unquoted, as `auto` stands alone.
    def self.check_names(declaration : Syntax::Declaration) : Nil
      declaration.values.skip(1).each { |value| quoted(value) }
    end

    # A bare name where a value goes is text left unquoted.
    def self.quoted(value : Syntax::Value) : Nil
      raise UnquotedTextError.new(value.position, value.text) if value.kind.name?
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

      types = node_type.declared_types(field)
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

    # A call's value against the attribute: what it gives, then each
    # fallback, a literal one as any value.
    def self.check_call(
      declaration : Syntax::Declaration,
      call : Syntax::Value,
      node_type : Domain::NodeType,
      field : String,
      schema : Domain::Schema,
    ) : Nil
      Functions.given(call, node_type, schema).try { |given| check_given(declaration, call, given, node_type, field) }
      Functions.fallbacks(call).each do |fallback|
        next check_call(declaration, fallback, node_type, field, schema) if Functions.value?(fallback)

        check(declaration, fallback, node_type.declared_types(field))
      end
    end

    # A node goes to no value, a hash to a hash or a list, as its values, and
    # a list to a list; their values each of the attribute's types.
    private def self.check_given(
      declaration : Syntax::Declaration,
      call : Syntax::Value,
      given : Functions::Given,
      node_type : Domain::NodeType,
      field : String,
    ) : Nil
      types = node_type.declared_types(field)
      hash = node_type.hash?(field)
      list = !hash && node_type.items.has_key?(field)
      shown = case given.shape
              in .node?  then Domain::Naming.article(given.types.first)
              in .hash?  then "a hash" unless hash || list
              in .list?  then "a list" unless list
              in .value? then nil
              end

      foreign = given.types.find { |type| !takes?(types, type) } unless shown
      shown ||= foreign.try { |type| Domain::Naming.article(type) }
      return unless shown

      raise EntriesExpectedError.new(call.position, declaration.property, shown) if hash && given.shape.value?

      raise TypeMismatchError.new(call.position, declaration.property, types, shown)
    end

    # A number and an integer take each other: a call's number may be whole.
    private def self.takes?(types : Array(String), type : String) : Bool
      return true if types.empty? || types.includes?(type)

      numbers = {Domain::Schema::NUMBER_TYPE, Domain::Schema::INTEGER_TYPE}
      numbers.includes?(type) && types.any? { |taken| numbers.includes?(taken) }
    end

    # One value against the types; a call's is the function's to check, and
    # an entry goes only to a hash.
    def self.check(declaration : Syntax::Declaration, value : Syntax::Value, types : Array(String)) : Nil
      return if value.kind.null?
      if value.kind.entry?
        raise TypeMismatchError.new(value.position, declaration.property, types, describe(value))
      end

      given = LITERALS[value.kind]? || return
      return if types.includes?(given)

      integer = given == LITERALS[Syntax::ValueKind::Number] && types.includes?(Domain::Schema::INTEGER_TYPE)
      return if integer && value.to_json_any.raw.is_a?(Int)

      shown = integer ? value.text : Domain::Naming.article(given)

      raise TypeMismatchError.new(value.position, declaration.property, types, shown)
    end
  end
end
