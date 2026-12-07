module Ctt::Functions
  struct Sort
    private def check_items(call : Declarations::Value, attribute : Attributes::Attribute, checking : Checking) : Nil
      keyed = checking.copy_with(item: item(attribute, checking))
      Functions.check(call.args.first, keyed)
      Functions.check_sort_key(call, call.args.first, keyed)
    end

    private def item(attribute : Attributes::Attribute, checking : Checking) : Given
      given = Given.read(attribute, checking.schema)
      return given.copy_with(shape: GivenShape::Entry) if attribute.collection.hash? && attribute.holds_values?

      given.item
    end

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
