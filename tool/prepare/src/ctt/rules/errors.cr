require "../diagnostics/errors"

module Ctt::Rules
  include ErrorMacros

  sheet_error ConversionInMapError, function : String,
    message: "a map rule only picks and orders what select() finds, and #{function}() converts it; " \
             "convert it in a target rule"

  sheet_error ValueInMapError, problem : String, message: problem do
    def self.literal(position : Position, given : String) : ValueInMapError
      new(position, "a map rule gives only what select() finds, auto, empty or none, not #{given}; " \
                    "give it in a target rule")
    end

    def self.primitive(position : Position, attribute : String, type : String) : ValueInMapError
      new(position, "'#{attribute}' is #{type}, which a map rule never fills; give it in a target rule")
    end
  end
end
