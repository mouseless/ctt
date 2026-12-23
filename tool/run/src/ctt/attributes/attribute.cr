module Ctt::Attributes
  class Attribute
    def mismatch(
      value : Trees::Value,
      position : Position,
      syntax : Syntax::Declaration,
      read : Declarations::Value? = nil,
      text : Bool = false,
      named : Bool = false,
    ) : Error?
      type = data_type || return nil
      names = text && DataType.names_only?(flat_types)
      return nil if !names && type.takes?(value)

      items = value.as_a? || [value]
      return text_mismatch(type, position, syntax, read) if names && items.any?(&.as_s?)

      foreign = items.find { |item| !type.takes?(item) }
      return nil if foreign.nil? || foreign.as_h?

      name = type.shown_refused(foreign) || (foreign.as_s? if named)
      shown = name || DataType.shown(foreign)
      misfit = DataType.of(foreign) unless name
      tip = read.try { |call| misfit.try { |found| Functions.tip(call, found, [type]) } }

      TypeMismatchError.new(position, syntax.property, [type], shown, tip, listed: !name.nil?)
    end

    private def text_mismatch(
      type : DataType,
      position : Position,
      syntax : Syntax::Declaration,
      read : Declarations::Value?,
    ) : Error
      text = StringType.new
      tip = read.try { |call| Functions.tip(call, text, [type]) }

      TypeMismatchError.new(position, syntax.property, [type], text.shown, tip)
    end
  end
end
