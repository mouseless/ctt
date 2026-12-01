module Ctt::Functions
  alias Entry = {String, JSON::Any}

  record Context,
    node : Trees::Node,
    ampersand : Trees::Node,
    earlier : Earlier,
    root : Trees::Node? = nil,
    index : Transforming::NodeIndex? = nil,
    place : String? = nil,
    entry : Entry? = nil,
    config : Hash(String, JSON::Any) = {} of String => JSON::Any,
    sourceless : Bool = false,
    holder : Trees::Node? = nil,
    held : JSON::Any? = nil
  record Result,
    value : JSON::Any? = nil,
    nodes : Array(Trees::Node) = [] of Trees::Node,
    error : Error? = nil,
    entry : Entry? = nil

  def self.listed(call : Declarations::Value, context : Context) : Result
    values = [] of JSON::Any
    nodes = [] of Trees::Node
    call.args.each do |argument|
      result = argument.evaluate(context)
      return result if result.error

      nodes.concat(result.nodes)
      given = result.value || next
      spread = (given.as_a? || given.as_h?.try(&.values)) if argument.kind.call?
      spread ? values.concat(spread) : values << given
    end

    Result.new(JSON::Any.new(values), nodes)
  end

  def self.bare_value(result : Result) : JSON::Any?
    return nil unless result.nodes.empty?

    given = result.value || return nil
    given unless given.raw.nil? || given.as_a?.try(&.empty?)
  end

  def self.key(written : Declarations::Value, context : Context) : String | Error
    key?(written, context) || NoKeyError.new(written.position, written.to_s, context.node, written.args.first.text)
  end

  def self.key?(written : Declarations::Value, context : Context) : String | Error | Nil
    result = written.evaluate(context)
    result.error.try { |error| return error }

    given = result.value
    empty = given.nil? || given.raw.nil? || given.as_a?.try(&.empty?)
    if empty && (found = result.nodes.first?)
      return KeyTypeError.new(written.position, written.to_s, "#{found.node_type.keyword} '#{found.shown_ref_id}'")
    end
    given = given || return nil

    given.as_s? || key_error(written, context.node, given)
  end

  private def self.key_error(call : Declarations::Value, node : Trees::Node, given : JSON::Any) : Error
    shown = case raw = given.raw
            when Int64, Float64 then "the number #{raw}"
            when Bool           then "the boolean #{raw}"
            when Array          then "a list"
            else                     "a hash"
            end

    KeyTypeError.new(call.position, call.to_s, shown)
  end

  abstract struct Function
    abstract def evaluate(call : Declarations::Value, context : Context) : Result
  end

  abstract struct ListFunction
    abstract def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
    abstract def action : Transforming::Action

    def evaluate(call : Declarations::Value, context : Context) : Result
      Functions.listed(call, context)
    end
  end

  abstract struct ReadingFunction
    abstract def evaluate(call : Declarations::Value, context : Context) : Result
  end
end
