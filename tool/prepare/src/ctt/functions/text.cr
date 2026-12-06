module Ctt::Functions
  abstract struct TextFunction
    TEXT = [Attributes::StringType.new.as(Attributes::DataType)]

    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each do |argument|
        Functions.check(argument, checking)
        shown = (argument.given(checking) || next).shown_misfit_values(TEXT) || next

        raise Attributes::TypeMismatchError.new(argument.position, "#{call.text}()", [Schemas::Schema::TYPE_STRING], shown)
      end
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      return Given.text(GivenShape::List) if splitting?

      list = call.args.first.given(checking).try { |given| given.shape.list? || given.shape.hash? }

      Given.text(list ? GivenShape::List : GivenShape::Value)
    end

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
