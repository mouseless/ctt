module Ctt::Functions
  struct Remove
    def check(
      declaration : Syntax::Declaration, call : Declarations::Value, items : Array(String)?, checking : Checking,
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

    def arguments : Range(Int32, Int32)
      1..MANY
    end
  end
end
