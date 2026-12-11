module Ctt::Declarations::Values
  struct Name < Value
    def check_literal(
      declaration : Syntax::Declaration, types : Attributes::Taken,
      call : Value? = nil,
      named : Bool = false,
      keyed : String? = nil,
    ) : Nil
      property = declaration.property
      if listing = Attributes::DataType.enum_of(Attributes::DataType.data(types))
        spelled = listing.matching(text, @syntax.exact)
        raise Attributes::AmbiguousEnumNameError.new(position, text, property, spelled) if spelled.size > 1
        raise Attributes::TypeMismatchError.new(position, property, types, text, listed: true) if spelled.empty?

        return
      end
      raise UnquotedTextError.new(position, text) unless named

      raise Attributes::TypeMismatchError.new(position, property, types, text, written: text.inspect)
    end
  end
end
