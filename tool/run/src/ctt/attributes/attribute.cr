module Ctt::Attributes
  struct Attribute
    def mismatch(value : Trees::Value, position : Position, syntax : Syntax::Declaration) : Error?
      type = data_type || return nil
      items = value.as_a? || [value]
      foreign = items.find { |item| !type.takes?(item) }
      return nil if foreign.nil? || foreign.as_h?

      shown = type.shown_refused(foreign) || DataType.shown(foreign)
      TypeMismatchError.new(position, syntax.property, [type.name], shown)
    end
  end
end
