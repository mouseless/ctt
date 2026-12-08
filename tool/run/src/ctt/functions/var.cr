module Ctt::Functions
  struct Var
    def evaluate(call : Declarations::Value, context : Context) : Result
      name = call.args.first.text
      found(Var.read(name, context), Var.kind(name, context))
    end

    def self.kind(name : String, context : Context) : Trees::CustomKind?
      found_on(name, context).try { |node, _| node.custom_kind(name) }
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

    private def found(value : Trees::Value?, kind : Trees::CustomKind?) : Result
      return Result.new if value.nil? || value.none?

      entry = value.as_h?.try { |pairs| pairs.first if pairs.size == 1 }
      Result.new(value, entry: entry, json: kind.try(&.json?) || false, text: kind.try(&.text?) || false)
    end
  end
end
