require "./function"

module Ctt::Functions
  # `exclude("Sale")`: takes its values out of a list; a node lacking the
  # list keeps lacking it. Its values may be `select()` or `var()`.
  struct Exclude < ListFunction
    NAME = "exclude"

    def calls : Enumerable(String)
      {"select", "var"}
    end

    # Only on a list, each value of its items' type, nodes from a call only
    # on a list of nodes; a bare name is text left unquoted.
    def check(
      declaration : Syntax::Declaration,
      items : Array(String)?,
      selectors : Transforming::SelectorChecker,
      nodes : Bool = false,
    ) : Nil
      call = declaration.value
      items || raise ExcludeOnSingleError.new(call.position, declaration.property)
      call.args.each do |argument|
        raise Transforming::UnquotedTextError.new(argument.position, argument.text) if argument.kind.name?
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

    # The nodes its calls give from `scope`, for a list of nodes.
    def nodes(call : Syntax::Value, scope : Domain::Node, ampersand : Domain::Node = scope) : Array(Domain::Node)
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
