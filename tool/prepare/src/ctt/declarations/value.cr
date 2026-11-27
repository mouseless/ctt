module Ctt::Declarations
  struct Value
    getter syntax : Syntax::Value
    getter args : Array(Value)
    getter from : Array(Value)

    delegate kind, text, position, selectors, null?, to: @syntax

    def initialize(@syntax : Syntax::Value)
      @args = @syntax.args.map { |arg| Value.new(arg).as(Value) }
      @from = @syntax.from.map { |arg| Value.new(arg).as(Value) }
    end

    def key : Value?
      @syntax.key_at.try { |at| args[at] }
    end

    def fallbacks : Array(Value)
      Functions.reading(@syntax).try(&.fallbacks(self)) || [] of Value
    end

    def literal_type : Attributes::DataType?
      Attributes::DataType.literal(kind)
    end

    def describe : String
      return Functions::Given::ENTRY if kind.entry?

      (literal_type.try(&.name) || kind.to_s.downcase).naming.article
    end

    def check_quoted : Nil
      raise UnquotedTextError.new(position, text) if kind.name?
    end

    def checked_auto? : Bool
      return false unless kind.name?
      return false if null?

      raise UnquotedTextError.new(position, text) unless text == Syntax::Value::WORD_AUTO

      true
    end

    def computed? : Bool
      Functions.computed?(@syntax)
    end

    def check_literal(declaration : Syntax::Declaration, types : Array(String)) : Nil
      return if kind.null?
      raise Attributes::TypeMismatchError.new(position, declaration.property, types, describe) if kind.entry?

      given = literal_type || return
      json = @syntax.to_json_any
      return if Attributes::DataType.takes?(types, json)

      shown = Attributes::DataType.shown_refused(types, json) ? text : given.name.naming.article

      raise Attributes::TypeMismatchError.new(position, declaration.property, types, shown)
    end
  end
end
