require "../diagnostics/errors"

module Ctt::Exports
  include ErrorMacros

  sheet_error UnknownOptionError < Diagnostics::UnknownNameError, name : String,
    message: "unknown option '#{name}'#{name.naming.hint(OPTIONS)}"
end
