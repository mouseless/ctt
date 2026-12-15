module Ctt::Functions
  struct Var
    def evaluate(call : Declarations::Value, context : Context) : Result
      name = call.args.first.text
      held, text = Var.lookup(name, context)

      found(held, text)
    end

    def self.lookup(name : String, context : Context) : {Trees::Value?, Bool}
      on = found_on(name, context)
      return {context.config[name]?, false} unless on

      node, held = on
      {held, node.custom_text?(name)}
    end

    def self.read(name : String, context : Context) : Trees::Value?
      held = held(name, context)

      held unless held.try(&.none?)
    end

    private def self.held(name : String, context : Context) : Trees::Value?
      found_on(name, context).try(&.[1]) || context.config[name]?
    end

    private def self.found_on(name : String, context : Context) : {Trees::Node, Trees::Value}?
      node = (context.holder || context.node).as(Trees::Node?)
      while node
        node.custom_before(name, context.rank).try { |value| return {node, value} }
        node = node.owner
      end
    end

    private def found(value : Trees::Value?, text : Bool) : Result
      return Result.new if value.nil? || value.none?

      entry = value.as_h?.try { |pairs| pairs.first if pairs.size == 1 }
      Result.new(value, entry: entry, text: text)
    end
  end
end
