module Ctt::Functions
  abstract struct TextFunction
    TEXT = [Attributes::StringType.new.as(Attributes::DataType)]

    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each do |argument|
        Functions.check(argument, checking)
        shown = misfit(argument.given(checking) || next) || next

        raise Attributes::TypeMismatchError.new(argument.position, "#{call.text}()", [Schemas::Schema::TYPE_STRING], shown)
      end
    end

    private def misfit(given : Given) : String?
      return given.shown_values if given.only_values? && given.shape.hash?

      given.shown_misfit_values(TEXT)
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      return Given.text(GivenShape::List) if splitting?

      list = call.args.first.given(checking).try(&.shape.list?)

      Given.text(list ? GivenShape::List : GivenShape::Value)
    end

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
