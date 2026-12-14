module Ctt::Functions
  record Listing, types : Attributes::Taken, attribute : String, declaration : Syntax::Declaration? = nil

  record Checking,
    node_type : Schemas::NodeType?,
    selectors : Selectors::SelectorChecker,
    place : Syntax::ContentPlace? = nil,
    read_tree : Trees::TreeName? = nil,
    attached : Given? = nil,
    current : Schemas::NodeType? = nil,
    testing : Bool = false,
    selecting : Bool = false,
    item : Given? = nil,
    target_side : Bool = false,
    listing : Listing? = nil,
    content : Given? = nil do
    def schema : Schemas::Schema
      selectors.schema
    end

    def custom_attributes : Attributes::CustomAttributes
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
    call.check(checking)
  end

  def self.check_item(item : Declarations::Value, checking : Checking) : Nil
    listing = checking.listing
    declaration = listing.try(&.declaration)
    literal = item.kind.name? ? !checking.schema.node_type(item.text) : !item.literal_type.nil?
    return check(item, checking) unless listing && declaration && literal

    item.check_literal(declaration, listing.types)
  end

  def self.given(call : Syntax::Value, checking : Checking) : Given?
    Declarations::Value.of(call).given(checking)
  end

  def self.computed?(value : Syntax::Value) : Bool
    return value.args.any? { |part| reading?(part) } if value.kind.entry?
    return !value.args.empty? if value.kind.json?
    return value.args.any? { |argument| reading?(argument) } if list(value)

    reading?(value)
  end

  def self.check_sort_key(call : Declarations::Value, key : Declarations::Value, checking : Checking) : Nil
    given = key.given(checking) || return
    keys = Attributes::DataType.flat(given.values || return)
    raise UnorderedSortKeysError.new(call.position, call.to_s, "JSON keys") if keys.any?(&.json?)

    raise UnorderedSortKeysError.new(call.position, call.to_s, "an enum's names") if keys.any?(Attributes::EnumType)
  end

  def self.unbuilt(call : Syntax::Value | Declarations::Value) : NoReturn
    raise Diagnostics::NotSupportedError.new(call.position, "#{call.text}()")
  end

  def self.check_count(call : Syntax::Value, function : Function) : Nil
    arguments = function.arguments
    return if arguments.includes?(call.args.size)

    raise ArgumentCountError.new(call.position, call.text, arguments, call.args.size)
  end

  abstract struct ListFunction
    abstract def check(
      syntax : Syntax::Declaration,
      call : Declarations::Value,
      attribute : Attributes::Attribute,
      checking : Checking,
    ) : Nil
  end

  abstract struct ReadingFunction
    abstract def check(call : Declarations::Value, checking : Checking) : Nil
    abstract def given(call : Declarations::Value, checking : Checking) : Given?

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
