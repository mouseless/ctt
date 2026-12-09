require "../declarations/checker"

module Ctt::Attributes
  struct CustomAttributeChecker < Declarations::Checker
    def check : Nil
      values.each do |value|
        value.check_quoted
        next unless value.reading

        rule.selectors.each do |selector|
          checking = calls(selectors.named_type_of(selector))
          Functions.check(value, checking)
          keyword = value.given(checking).try(&.node_or_warn(value, syntax.property, selectors)) || next
          raise CustomNodeError.new(value.position, syntax.property, keyword.naming.article)
        end
      end
    end
  end
end
