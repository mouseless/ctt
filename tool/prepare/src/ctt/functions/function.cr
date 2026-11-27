module Ctt::Functions
  record Checking,
    node_type : Schemas::NodeType?,
    selectors : Selectors::SelectorChecker,
    place : Syntax::ContentPlace? = nil do
    def schema : Schemas::Schema?
      selectors.schema
    end

    def custom_attributes : Config::CustomAttributes
      selectors.custom_attributes
    end
  end

  def self.list(call : Syntax::Value) : ListFunction?
    FUNCTIONS[call.text]?.as?(ListFunction) if call.kind.call?
  end

  def self.reading(call : Syntax::Value) : ReadingFunction?
    FUNCTIONS[call.text]?.as?(ReadingFunction) if call.kind.call?
  end

  def self.reading?(call : Syntax::Value) : Bool
    !reading(call).nil?
  end

  def self.checked_list(call : Syntax::Value) : ListFunction?
    function = list(call) || return nil
    check_count(call, function)

    function
  end

  def self.check(call : Declarations::Value, checking : Checking) : Nil
    return check_literal(call, checking) unless call.kind.call?

    function = reading(call.syntax) || unbuilt(call.syntax)
    check_count(call.syntax, function)

    function.check(call, checking)
  end

  private def self.check_literal(value : Declarations::Value, checking : Checking) : Nil
    return unless value.kind.name?
    return if value.null?
    return if checking.schema.try(&.node_type(value.text))

    value.check_quoted
  end

  def self.null_argument(call : Syntax::Value) : Syntax::Value?
    return nil unless call.kind.call?

    (call.args + call.from).each do |argument|
      return argument if argument.null?

      null_argument(argument).try { |found| return found }
    end
  end

  def self.given(call : Syntax::Value, checking : Checking) : Given?
    unless call.kind.call?
      named = checking.schema.try(&.node_type(call.text)) if call.kind.name?
      return Given.nodes(named.keyword) if named

      return Attributes::DataType.literal(call.kind).try { |type| Given.values([type]) }
    end

    reading(call).try(&.given(call, checking))
  end

  def self.computed?(value : Syntax::Value) : Bool
    return value.args.any? { |part| reading?(part) } if value.kind.entry?
    return value.args.any? { |argument| reading?(argument) } if list(value)

    reading?(value)
  end

  def self.unbuilt(call : Syntax::Value) : NoReturn
    raise Diagnostics::NotSupportedError.new(call.position, "#{call.text}()")
  end

  def self.check_count(call : Syntax::Value, function : Function) : Nil
    arguments = function.arguments
    return if arguments.includes?(call.args.size)

    raise ArgumentCountError.new(call.position, call.text, arguments, call.args.size)
  end

  abstract struct ListFunction
    abstract def check(
      declaration : Syntax::Declaration, call : Declarations::Value, items : Array(String)?, checking : Checking,
      nodes : Bool = false,
    ) : Nil
  end

  abstract struct ReadingFunction
    abstract def check(call : Declarations::Value, checking : Checking) : Nil
    abstract def given(call : Syntax::Value, checking : Checking) : Given?

    def fallbacks(call : Declarations::Value) : Array(Declarations::Value)
      [] of Declarations::Value
    end

    def attribute_read(call : Syntax::Value) : Syntax::Value?
    end

    def reads_inherited? : Bool
      false
    end
  end

  abstract struct Function
    MANY = Int32::MAX

    abstract def arguments : Range(Int32, Int32)
  end
end
