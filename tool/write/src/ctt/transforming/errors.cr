require "../diagnostics/errors"

module Ctt::Transforming
  include ErrorMacros

  sheet_error NoRuleError, only_nested : Bool = false,
    message: "no rule starts here#{only_nested ? "; its block holds only nested rules" : ""}"
  located_error NotBuiltRuleKindError < Diagnostics::UnbuiltError, rule_kind : String,
    message: "'inspect #{rule_kind}' is not supported yet"
end
