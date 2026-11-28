require "../diagnostics/errors"

module Ctt::Rules
  include ErrorMacros

  sheet_error ValueInMapError, given : String,
    message: "a map rule gives only what select() finds, auto, empty or none, not #{given}; give it in a target rule"
end
