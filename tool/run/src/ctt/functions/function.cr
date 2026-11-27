module Ctt::Functions
  alias Earlier = Hash({Trees::Node, String}, JSON::Any?)

  alias Entry = {String, JSON::Any}

  record Context,
    node : Trees::Node,
    ampersand : Trees::Node,
    earlier : Earlier,
    root : Trees::Node? = nil,
    index : Transforming::NodeIndex? = nil,
    place : String? = nil,
    entry : Entry? = nil,
    config : Hash(String, JSON::Any) = {} of String => JSON::Any
  record Result,
    value : JSON::Any? = nil,
    nodes : Array(Trees::Node) = [] of Trees::Node,
    error : Error? = nil,
    entry : Entry? = nil

  def self.evaluate(value : Syntax::Value, context : Context) : Result
    return Result.new(value.to_json_any) unless value.kind.call?

    reading(value).try { |function| return function.evaluate(value, context) }
    listed(value, context)
  end

  private def self.listed(call : Syntax::Value, context : Context) : Result
    values = [] of JSON::Any
    nodes = [] of Trees::Node
    call.args.each do |argument|
      result = evaluate(argument, context)
      return result if result.error

      nodes.concat(result.nodes)
      given = result.value || next
      spread = (given.as_a? || given.as_h?.try(&.values)) if argument.kind.call?
      spread ? values.concat(spread) : values << given
    end

    Result.new(JSON::Any.new(values), nodes)
  end

  def self.key(written : Syntax::Value, context : Context) : String | Error
    key?(written, context) || NoKeyError.new(written.position, written.to_s, context.node, written.args.first.text)
  end

  def self.key?(written : Syntax::Value, context : Context) : String | Error | Nil
    result = evaluate(written, context)
    result.error.try { |error| return error }

    given = result.value || return nil

    given.as_s? || key_error(written, context.node, given)
  end

  private def self.key_error(call : Syntax::Value, node : Trees::Node, given : JSON::Any) : Error
    shown = case raw = given.raw
            when Int64, Float64 then "the number #{raw}"
            when Bool           then "the boolean #{raw}"
            when Array          then "a list"
            else                     "a hash"
            end

    KeyTypeError.new(call.position, call.to_s, shown)
  end

  abstract struct ListFunction
    abstract def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
    abstract def action : Transforming::Action
  end

  abstract struct ReadingFunction
    abstract def evaluate(call : Syntax::Value, context : Context) : Result
  end
end
