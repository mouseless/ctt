module Ctt::Functions
  def self.tip(
    value : Declarations::Value,
    given : Given,
    wanted : Array(Attributes::DataType),
    shown : String,
  ) : String?
    return unless given.shape.value? || given.shape.list?

    misfit = given.misfit_value(wanted) || return
    return unless misfit.shown == shown

    tip(value, misfit, wanted)
  end

  def self.tip(
    value : Declarations::Value,
    misfit : Attributes::DataType,
    wanted : Array(Attributes::DataType),
  ) : String?
    return unless value.reading
    return if wanted.any?(Attributes::UnionType)

    Conversion::ALL.find(&.converts?(misfit, wanted)).try(&.tip(value))
  end

  abstract struct Conversion
    TRIES = "tries it as the rule runs"
    ALL   = [AsString.new, AsNumber.new, AsBoolean.new, AsEnum.new] of Conversion

    abstract def taken : Array(Attributes::DataType)
    abstract def gives : Attributes::DataType
    abstract def name : String
    abstract def effect : String

    def converts?(misfit : Attributes::DataType, wanted : Array(Attributes::DataType)) : Bool
      Given.takes?(taken, misfit, names?) && Given.takes?(wanted, gives) && !Given.takes?([gives], misfit)
    end

    def names? : Bool
      false
    end

    def tip(value : Declarations::Value) : String
      "#{name}(#{value}) #{effect}"
    end

    def check(call : Declarations::Value, checking : Checking) : Nil
      argument = call.args.first
      Functions.check(argument, checking)
      given = argument.given(checking) || return
      shown = given.shape.hash? ? given.shown_values : given.shown_misfit_values(taken, names?)
      return unless shown

      raise Attributes::TypeMismatchError.new(argument.position, "#{call.text}()", taken.map(&.name), shown)
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      list = call.args.first.given(checking).try { |given| given.shape.list? || given.shape.hash? }

      Given.values([gives], list ? GivenShape::List : GivenShape::Value)
    end

    def arguments : Range(Int32, Int32)
      1..1
    end
  end
end
