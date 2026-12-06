module Ctt::Functions
  struct Var
    def evaluate(call : Declarations::Value, context : Context) : Result
      found(Var.read(call.args.first.text, context))
    end

    def self.read(name : String, context : Context) : Trees::Value?
      held = held(name, context)

      held unless held.try(&.none?)
    end

    private def self.held(name : String, context : Context) : Trees::Value?
      node = (context.holder || context.node).as(Trees::Node?)
      while node
        node.custom_before(name, context.rank).try { |value| return value }
        node = node.owner
      end

      context.config[name]?
    end

    private def found(value : Trees::Value?) : Result
      return Result.new if value.nil? || value.none?

      Result.new(value, entry: value.as_h?.try { |pairs| pairs.first if pairs.size == 1 })
    end
  end
end
