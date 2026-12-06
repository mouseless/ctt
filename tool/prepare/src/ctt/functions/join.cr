module Ctt::Functions
  struct Join
    def check(call : Declarations::Value, checking : Checking) : Nil
      call.args.each do |argument|
        Functions.check(argument, checking)
        shown = argument.given(checking).try(&.shown_misfit_values(TextFunction::TEXT)) || next

        raise Attributes::TypeMismatchError.new(argument.position, "#{call.text}()", [Schemas::Schema::TYPE_STRING], shown)
      end
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      Given.text
    end

    def arguments : Range(Int32, Int32)
      1..2
    end
  end
end
