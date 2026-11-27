require "../declarations/checker"

module Ctt::Attributes
  struct CustomAttributeChecker < Declarations::Checker
    def check : Nil
      values.each do |value|
        next unless Functions.reading?(value.syntax)

        rule.selectors.each do |selector|
          checking = Functions::Checking.new(selectors.named_type_of(selector), selectors)
          Functions.check(value, checking)
          keyword = Functions.given(value.syntax, checking).try(&.node) || next
          raise CustomNodeError.new(value.position, declaration.property, keyword.naming.article)
        end
      end
    end
  end
end
