module Ctt::Functions
  struct AsEnum
    def name : String
      NAME
    end

    def effect : String
      TRIES
    end

    def names? : Bool
      true
    end

    def taken : Array(Attributes::DataType)
      [Attributes::StringType.new, gives] of Attributes::DataType
    end

    def gives : Attributes::DataType
      Attributes::EnumType.new([] of String)
    end

    def converts?(misfit : Attributes::DataType, wanted : Array(Attributes::DataType)) : Bool
      return false if misfit.is_a?(Attributes::EnumType)

      Given.takes?(taken, misfit) && !Attributes::DataType.enum_of(wanted).nil?
    end

    def check(call : Declarations::Value, checking : Checking) : Nil
      argument = call.args.first
      argument.kind.name? ? Functions.check_item(argument, checking) : super
      listing = checking.listing || return
      return if AsEnum.listed(listing)

      raise EnumOutsideError.new(call.position, listing.attribute)
    end

    def given(call : Declarations::Value, checking : Checking) : Given?
      listed = checking.listing.try { |listing| AsEnum.listed(listing) } || return nil
      list = call.args.first.given(checking).try { |given| given.shape.list? || given.shape.hash? }

      Given.values([listed.as(Attributes::DataType)], list ? GivenShape::List : GivenShape::Value)
    end

    def self.listed(listing : Listing) : Attributes::EnumType?
      Attributes::DataType.enum_of(Attributes::DataType.data(listing.types))
    end
  end
end
