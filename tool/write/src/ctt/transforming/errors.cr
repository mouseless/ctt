require "../diagnostics/errors"

module Ctt::Transforming
  include ErrorMacros

  sheet_error NoRuleError, said : String = "no rule starts here",
    message: said
end
