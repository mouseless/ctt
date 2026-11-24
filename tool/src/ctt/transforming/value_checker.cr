module Ctt::Transforming
  module ValueChecker
    AUTO = "auto"
    NULL = "null"

    EMPTY = {
      Domain::Schema::TYPE_STRING  => JSON::Any.new(""),
      Domain::Schema::TYPE_NUMBER  => JSON::Any.new(0_i64),
      Domain::Schema::TYPE_INTEGER => JSON::Any.new(0_i64),
    }

    UNION = "union"

    LITERALS = {
      Syntax::ValueKind::Text    => Domain::Schema::TYPE_STRING,
      Syntax::ValueKind::Number  => Domain::Schema::TYPE_NUMBER,
      Syntax::ValueKind::Boolean => Domain::Schema::TYPE_BOOLEAN,
    }

    def self.describe(value : Syntax::Value) : String
      return Functions::Given::ENTRY if value.kind.entry?

      Domain::Naming.article(LITERALS[value.kind]? || value.kind.to_s.downcase)
    end

    def self.check_names(declaration : Syntax::Declaration) : Nil
      declaration.values.skip(1).each { |value| quoted(value) }
    end

    def self.quoted(value : Syntax::Value) : Nil
      raise UnquotedTextError.new(value.position, value.text) if value.kind.name?
    end

    def self.null?(value : Syntax::Value) : Bool
      value.kind.name? && !value.exact && value.text == NULL
    end

    def self.auto?(value : Syntax::Value) : Bool
      return false unless value.kind.name?
      return false if null?(value)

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

    def self.empty(node_type : Domain::NodeType, field : String, declaration : Syntax::Declaration) : JSON::Any
      return JSON::Any.new({} of String => JSON::Any) if node_type.hash?(field)
      return JSON::Any.new([] of JSON::Any) if node_type.collection?(field)

      types = node_type.declared_types(field)
      return JSON::Any.new({} of String => JSON::Any) if types.empty?

      empty = EMPTY[types.first]? if types.size == 1
      type = types.size == 1 ? types.first : UNION
      empty || raise NoEmptyValueError.new(declaration.value.position, declaration.property, type)
    end

    def self.computed?(declaration : Syntax::Declaration) : Bool
      declaration.values.any? { |value| Functions.computed?(value) }
    end

    private def self.entries(values : Array(Syntax::Value)) : JSON::Any
      JSON::Any.new(values.to_h { |entry| {entry.args.first.text, entry.args.last.to_json_any} })
    end

    def self.check(declaration : Syntax::Declaration, types : Array(String)) : Nil
      declaration.values.each { |value| check(declaration, value, types) }
    end

    def self.check_entries(
      declaration : Syntax::Declaration,
      types : Array(String),
      checking : Functions::Checking,
    ) : Nil
      declaration.values.each do |value|
        if value.kind.entry?
          value.args.each { |part| Functions.check(part, checking) if part.kind.call? }
          check_part(declaration, value.args.first, [Domain::Schema::TYPE_STRING], checking)
          check_part(declaration, value.args.last, types, checking)

          next check(declaration, value.args.last, types)
        end
        next if value.kind.null? || value.kind.empty? || Functions.reading?(value)

        given = LITERALS[value.kind]?.try { |type| Domain::Naming.article(type) } || value.to_s

        raise EntriesExpectedError.new(value.position, declaration.property, given)
      end
    end

    private def self.check_part(
      declaration : Syntax::Declaration,
      part : Syntax::Value,
      types : Array(String),
      checking : Functions::Checking,
    ) : Nil
      return unless Functions.reading?(part)

      ([part] + Functions.fallbacks(part)).each do |read|
        keyword = Functions.given(read, checking).try(&.node) || next

        raise TypeMismatchError.new(part.position, declaration.property, types, Domain::Naming.article(keyword))
      end
    end

    def self.check_call(
      declaration : Syntax::Declaration,
      call : Syntax::Value,
      node_type : Domain::NodeType,
      field : String,
      selectors : SelectorChecker,
    ) : Nil
      checking = Functions::Checking.new(node_type, selectors, declaration.place)
      Functions.given(call, checking).try { |given| Takes.check_data(declaration, call, given, node_type, field) }
      Functions.fallbacks(call).each do |fallback|
        next check_call(declaration, fallback, node_type, field, selectors) if Functions.reading?(fallback)

        named = Functions.given(fallback, checking).try { |given| given if given.reaches_nodes? }
        next Takes.check_data(declaration, call, named, node_type, field) if named

        check(declaration, fallback, node_type.declared_types(field))
      end
    end

    def self.check(declaration : Syntax::Declaration, value : Syntax::Value, types : Array(String)) : Nil
      return if value.kind.null?
      if value.kind.entry?
        raise TypeMismatchError.new(value.position, declaration.property, types, describe(value))
      end

      given = LITERALS[value.kind]? || return
      return if Domain::Schema.takes?(types, Domain::Schema.primitive_type(value.to_json_any).not_nil!)

      integer = given == LITERALS[Syntax::ValueKind::Number] && types.includes?(Domain::Schema::TYPE_INTEGER)

      shown = integer ? value.text : Domain::Naming.article(given)

      raise TypeMismatchError.new(value.position, declaration.property, types, shown)
    end
  end
end
