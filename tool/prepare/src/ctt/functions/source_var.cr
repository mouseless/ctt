module Ctt::Functions
  struct SourceVar
    def check(call : Declarations::Value, checking : Checking) : Nil
      raise SourceVarInSourceError.new(call.position) unless checking.read_tree || checking.target_side

      name = call.args.first
      names = checking.custom_attributes.source_names
      return if names.includes?(name.text)

      raise UnknownCustomAttributeError.new(name.position, name.text, names)
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      Var.new.given(call, checking)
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
