require "../declarations/checker"

module Ctt::Attributes
  struct CustomAttributeChecker < Declarations::Checker
    def check : Nil
      values.each do |value|
        next unless value.reading

        rule.selectors.each do |selector|
          checking = Functions::Checking.new(selectors.named_type_of(selector), selectors)
          Functions.check(value, checking)
          keyword = value.given(checking).try(&.node) || next
          raise CustomNodeError.new(value.position, declaration.property, keyword.naming.article)
        end
      end
    end
  end
end
