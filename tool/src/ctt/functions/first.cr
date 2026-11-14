require "./function"

module Ctt::Functions
  # `first(select(...))`: a list's first item, none when it's empty; only
  # of nodes so far.
  struct First < NodeFunction
    NAME = "first"

    def calls : Enumerable(String)
      {Select::NAME}
    end

    def check(call : Syntax::Value, selectors : Transforming::SelectorChecker) : Nil
      call.args.each do |argument|
        raise Diagnostics::NotSupportedError.new(call.position, "#{NAME}()") unless argument.kind.call?

        Functions.check_nodes(argument, selectors)
      end
    end

    def nodes(call : Syntax::Value, scope : Domain::Node, ampersand : Domain::Node) : Array(Domain::Node)
      Functions.nodes(call.args.first, scope, ampersand).first(1)
    end
  end
end
