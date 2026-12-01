module Ctt::Parsing
  include ErrorMacros

  sheet_error AfterSelectorError < Diagnostics::SyntaxError, found : String,
    message: "unexpected #{found} after the selector"
end
