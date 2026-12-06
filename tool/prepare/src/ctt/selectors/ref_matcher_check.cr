module Ctt::Selectors
  struct RefMatcherCheck
    def initialize(
      @attribute : Attributes::Attribute,
      @matcher : AttributeMatcher,
      @expected : Syntax::Value,
      @given : Functions::Given?,
    )
    end

    def mismatch : String?
      return nil if @expected.kind.null? || @expected.kind.empty?
      return nil unless @matcher.equal? || @matcher.includes?
      return MatcherCheck::ITSELF if @matcher.includes? && @attribute.collection.single?
      return shown if @matcher.equal? && !@attribute.collection.single?

      given = @given || return shown
      node = given.node || return given.shown_item
      held = @attribute.node_type || return nil
      return nil if given.either || node == Functions::Given::NODE

      shown unless node.naming.same?(held)
    end

    private def shown : String
      literal = Attributes::DataType.literal(@expected.kind).try(&.name.naming.article)

      @given.try(&.shown) || literal || Functions::Given::VALUE
    end
  end
end
