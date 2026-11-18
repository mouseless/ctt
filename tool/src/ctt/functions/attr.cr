require "./function"

module Ctt::Functions
  # `attr(name)`: the node's attribute as earlier orders left it, a generated
  # ID too, or its fallback, `attr(name, "none")`; `of` isn't built yet.
  struct Attr < ValueFunction
    NAME = "attr"

    def calls : Enumerable(String)
      {NAME, Keys::NAME}
    end

    def check(call : Syntax::Value) : Nil
      call.args.skip(1).each { |argument| Functions.check_value(argument) if argument.kind.call? }
    end

    def value(call : Syntax::Value, node : Domain::Node) : JSON::Any?
      name = call.args.first.text
      found = node.field(name)
      found ||= JSON::Any.new(node.id.text) if node.node_type.id?(name)

      found || call.args[1]?.try { |fallback| Functions.value(fallback, node) }
    end
  end
end
