module Ctt::Declarations
  abstract class Value
    getter syntax : Syntax::Value
    getter args : Array(Value)
    getter from : Array(Value)
    getter endings : Array(Functions::Ending) { selectors.map { |selector| Functions::Ending.new(selector) } }

    delegate kind, text, position, selectors, auto?, auto_built?, type_name, named_type, to: @syntax

    NONE = [] of Value

    def self.of(syntax : Syntax::Value) : Value
      case syntax.kind
      in .call?  then Values::Call.new(syntax)
      in .entry? then Values::Entry.new(syntax)
      in .block? then Values::Block.new(syntax)
      in .empty? then Values::Empty.new(syntax)
      in .name?  then syntax.auto? ? Values::Auto.new(syntax) : Values::Name.new(syntax)
      in .none?  then Values::None.new(syntax)
      in .json?  then Values::Json.new(syntax)
      in .text?, .number?, .boolean?
        Values::Literal.new(syntax)
      end
    end

    def initialize(@syntax : Syntax::Value)
      @args = Value.all(@syntax.args)
      @from = Value.all(@syntax.from)
    end

    def self.all(syntaxes : Array(Syntax::Value)) : Array(Value)
      return NONE if syntaxes.empty?

      syntaxes.map { |arg| Value.of(arg) }
    end

    def check(checking : Functions::Checking) : Nil
      return unless kind.name?
      return if checking.schema.node_type(text)
      return if Functions::Move.id_name(@syntax)

      check_quoted
    end

    def given(checking : Functions::Checking) : Functions::Given?
      named = checking.schema.node_type(text) if kind.name?
      return Functions::Given.nodes(named.keyword) if named

      literal_type.try { |type| Functions::Given.values([type]) }
    end

    def taken(call : Value, checking : Functions::Checking) : Functions::Given?
      check(checking)
      found = given(checking) || return nil
      found.node_or_warn(self, "#{call.text}()", checking.selectors)

      found
    end

    def refuse_node(call : Value, checking : Functions::Checking) : Nil
      node = given(checking).try(&.node_or_warn(self, "#{call.text}()", checking.selectors)) || return

      raise Attributes::CustomNodeError.new(position, "#{call.text}()", node.naming.article)
    end

    def list : Functions::ListFunction?
    end

    def checked_list : Functions::ListFunction?
      found = list || return nil
      Functions.check_count(@syntax, found)

      found
    end

    def reading : Functions::ReadingFunction?
    end

    def to_s(io : IO) : Nil
      @syntax.to_s(io)
    end

    def key : Value?
      @syntax.key_at.try { |at| args[at] }
    end

    def fallbacks : Array(Value)
      reading.try(&.fallbacks(self)) || [] of Value
    end

    def literal_type : Attributes::DataType?
      Attributes::DataType.literal(kind)
    end

    def describe : String
      return Functions::Given::ENTRY if kind.entry?
      return text if kind.none?

      literal_type.try(&.shown) || kind.to_s.downcase.naming.article
    end

    def check_quoted : Nil
      raise UnquotedTextError.new(position, text) if kind.name?
    end

    def checked_auto?(named : Bool = false) : Bool
      return false unless kind.name?
      return true if auto?
      raise UnquotedTextError.new(position, text) unless named

      false
    end

    def computed? : Bool
      Functions.computed?(@syntax)
    end

    def check_literal(
      declaration : Syntax::Declaration, types : Attributes::Taken,
      call : Value? = nil,
      named : Bool = false,
      keyed : String? = nil,
    ) : Nil
      return if kind.none?
      raise Attributes::TypeMismatchError.new(position, declaration.property, types, describe) if kind.entry?

      given = literal_type || return
      data = Attributes::DataType.data(types)
      flat = Attributes::DataType.flat(data)
      if given.json? && flat.none?(&.json?)
        raise Attributes::TypeMismatchError.new(position, declaration.property, types, given.shown)
      end
      if !given.json? && !flat.empty? && flat.all?(&.json?)
        raise Attributes::JsonExpectedError.new(position, declaration.property, given.shown, to_s)
      end

      held = @syntax.to_value
      literals = flat.reject(Attributes::EnumType)
      return if Attributes::DataType.takes?(literals, held)

      shown = Attributes::DataType.shown_refused(literals, held) ? text : given.shown
      tip = call.try { |read| Functions.tip(read, given, data) }
      tip ||= keyed.try { |type| Attributes::TypeMismatchError.key_tip(text, type) } if kind.text?
      written = Attributes::DataType.enum_of(data).try(&.written(text)) if kind.text?

      raise Attributes::TypeMismatchError.new(position, declaration.property, types, shown, tip, written)
    end
  end
end
