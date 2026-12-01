module Ctt::Functions
  struct Var
    def check(call : Declarations::Value, checking : Checking) : Nil
      name = call.args.first
      names = checking.custom_attributes.names
      return if names.includes?(name.text)

      raise UnknownCustomAttributeError.new(name.position, name.text, names)
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      custom_attributes = checking.custom_attributes
      setting = custom_attributes.config[call.args.first.text]? || return nil
      return nil if custom_attributes.ruled.includes?(setting.name)

      values = setting.values
      if values.first.kind.entry?
        held = values.compact_map { |value| Attributes::DataType.literal(value.args.last.kind) }.uniq

        return Given.new(values: held, shape: values.size == 1 ? GivenShape::Entry : GivenShape::Hash)
      end

      types = values.compact_map { |value| Attributes::DataType.literal(value.kind) }.uniq
      single = values.size == 1 && !values.first.kind.empty?
      return Given.new(values: types, shape: GivenShape::List, several: values.size > 1) unless single

      Given.values(types)
    end

    def attribute_read(call : Syntax::Value) : Syntax::Value?
      call.args.first
    end

    def reads_inherited? : Bool
      true
    end

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
