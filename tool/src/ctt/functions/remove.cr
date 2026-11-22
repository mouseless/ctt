require "./function"

module Ctt::Functions
  # `remove("Sale")`; a node lacking the list keeps lacking it.
  struct Remove < ListFunction
    NAME = "remove"

    def arguments : Range(Int32, Int32)
      1..MANY
    end

    def calls : Enumerable(String)
      {"select", "var"}
    end

    def check(
      declaration : Syntax::Declaration,
      items : Array(String)?,
      selectors : Transforming::SelectorChecker,
      nodes : Bool = false,
    ) : Nil
      call = declaration.value
      items || raise RemoveOnSingleError.new(call.position, declaration.property)
      call.args.each do |argument|
        Transforming::ValueChecker.quoted(argument)
        next Transforming::ValueChecker.check(declaration, argument, items) unless argument.kind.call?

        Functions.check_nodes(argument, selectors)
        given = foreign(argument, items, selectors, nodes) || next

        raise Transforming::TypeMismatchError.new(argument.position, declaration.property, items, given)
      end
    end

    # The nodes a call gives that the list can't take, as a message names
    # them: on a list of values any, "a node" for a selector naming no type;
    # on a list of nodes, a node type it names other than the items'.
    private def foreign(
      call : Syntax::Value,
      items : Array(String),
      selectors : Transforming::SelectorChecker,
      nodes : Bool,
    ) : String?
      named = call.selectors.compact_map { |selector| selectors.node_type_of(selector).try(&.keyword) }
      given = nodes ? named.find { |keyword| !items.includes?(keyword) } : named.first? || "node"

      given.try { |keyword| Domain::Naming.article(keyword) }
    end

    # For a list of nodes.
    def nodes(call : Syntax::Value, scope : Domain::Node, ampersand : Domain::Node) : Array(Domain::Node)
      call.args.flat_map { |argument| Functions.nodes(argument, scope, ampersand) }
    end

    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      held.try { |list| JSON::Any.new(list - values) }
    end

    def verb : String
      Output::Explainer::REMOVED
    end
  end
end
