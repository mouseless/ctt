require "./function"

module Ctt::Functions
  struct Var < ReadingFunction
    NAME = "var"

    def arguments : Range(Int32, Int32)
      1..1
    end

    def calls : Enumerable(String)
      [] of String
    end

    def check(call : Syntax::Value, checking : Checking) : Nil
      name = call.args.first
      names = checking.customs.names
      return if names.includes?(name.text)

      raise UnknownCustomPropertyError.new(name.position, name.text, names)
    end

    def given(call : Syntax::Value, checking : Checking) : Given?
      customs = checking.customs
      setting = customs.config[call.args.first.text]? || return nil
      return nil if customs.ruled.includes?(setting.name)

      values = setting.values
      types = values.compact_map { |value| Transforming::ValueChecker::LITERALS[value.kind]? }.uniq
      single = values.size == 1 && !values.first.kind.empty?
      return Given.new(values: types, shape: GivenShape::List, several: values.size > 1) unless single

      Given.values(types)
    end

    def evaluate(call : Syntax::Value, context : Context) : Result
      name = call.args.first.text
      node = context.node.as(Domain::Node?)
      while node
        node.custom[name]?.try { |value| return Result.new(value) }
        node = node.owner
      end

      Result.new(context.config[name]?)
    end
  end
end
