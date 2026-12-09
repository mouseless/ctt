module Ctt::Functions
  def self.check_texts(call : Declarations::Value, arguments : Array(Declarations::Value), checking : Checking) : Nil
    arguments.each do |argument|
      check(argument, checking)
      given = argument.given(checking) || next
      shown = given.shown_misfit_values(TextFunction::TEXT) || next
      tip = tip(argument, given, TextFunction::TEXT, shown)

      taken = [Schemas::Schema::TYPE_STRING]
      raise Attributes::TypeMismatchError.new(argument.position, "#{call.text}()", taken, shown, tip)
    end
  end

  abstract struct TextFunction
    TEXT = [Attributes::StringType.new.as(Attributes::DataType)]

    def check(call : Declarations::Value, checking : Checking) : Nil
      Functions.check_texts(call, call.args, checking)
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
