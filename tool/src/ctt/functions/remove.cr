require "./function"

module Ctt::Functions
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
      call : Declarations::Value,
      items : Array(String)?,
      checking : Checking,
      nodes : Bool = false,
    ) : Nil
      items || raise RemoveOnSingleError.new(call.position, declaration.property)
      call.args.each do |argument|
        argument.check_quoted
        next argument.check_literal(declaration, items) unless argument.kind.call?

        Functions.check(argument, checking)
        given = Functions.given(argument.syntax, checking) || next

        check_items(declaration, argument, given, items, nodes)
      end
    end

    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      held.try { |list| JSON::Any.new(list - values) }
    end

    def action : Transforming::Action
      Transforming::Action::Remove
    end

    private def check_items(
      declaration : Syntax::Declaration,
      call : Declarations::Value,
      given : Functions::Given,
      items : Array(String),
      nodes : Bool,
    ) : Nil
      shown = nodes ? given.shown_misfit_nodes(items) : given.shown_misfit_values(items)
      return unless shown

      raise Attributes::TypeMismatchError.new(call.position, declaration.property, items, shown)
    end
  end
end
