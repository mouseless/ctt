require "../diagnostics/errors"

module Ctt::Rules
  include ErrorMacros

  sheet_error FitsNoNodeError < Diagnostics::SheetError, selectors : String, attribute : String,
    message: "none of the nodes '#{selectors}' hits has '#{attribute}'" do
    CODE = Attributes::UnknownAttributeError::CODE
  end

  sheet_error NoHitError, selectors : String, rule_at : Position? = nil, message: "'#{selectors}' hits no node",
    hint: Output::Question.new(Transforming::Result::RULE_KIND_SOURCE, (rule_at || position).to_s, misses: true)
end
