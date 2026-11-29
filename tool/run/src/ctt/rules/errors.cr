module Ctt::Rules
  include ErrorMacros

  sheet_error FitsNoNodeError < Diagnostics::SheetError, selectors : String, attribute : String,
    message: "none of the nodes '#{selectors}' hits has '#{attribute}'" do
    CODE = Attributes::UnknownAttributeError::CODE
  end

  sheet_error NoHitError,
    selectors : String,
    rule_at : Position? = nil,
    rule_kind : String? = Transforming::Result::RULE_KIND_SOURCE,
    message: "'#{selectors}' hits no node",
    hint: (Diagnostics::Question.new(rule_kind, (rule_at || position).to_s, misses: true) if rule_kind)
end
