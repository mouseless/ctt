require "./function"

module Ctt::Functions
  # `first(select(...), default)`, the default where the list is empty; only
  # of nodes so far.
  struct First < NodeFunction
    NAME = "first"

    def arguments : Range(Int32, Int32)
      1..2
    end

    def calls : Enumerable(String)
      {Select::NAME, NAME}
    end

    def check(call : Syntax::Value, selectors : Transforming::SelectorChecker) : Nil
      call.args.each do |argument|
        Functions.unbuilt(call) unless argument.kind.call?

        Functions.check_nodes(argument, selectors)
      end
    end

    def nodes(call : Syntax::Value, scope : Domain::Node, ampersand : Domain::Node) : Array(Domain::Node)
      found = Functions.nodes(call.args.first, scope, ampersand).first(1)
      return found unless found.empty?

      call.args[1]?.try { |default| Functions.nodes(default, scope, ampersand) } || found
    end
  end
end
