module Ctt::Transforming
  class Program
    getter source_steps : Array(Declarations::Step)
    getter target_steps : Array(Declarations::Step)
    getter rules : Array(HistoryRule)
    getter warnings : Array(Diagnostics::Diagnostic)

    getter custom_attributes : Hash(String, Syntax::CustomAttribute)
    getter config : Hash(String, JSON::Any)

    def initialize(
      @source_steps : Array(Declarations::Step),
      @rules : Array(HistoryRule),
      @warnings : Array(Diagnostics::Diagnostic),
      @custom_attributes = {} of String => Syntax::CustomAttribute,
      @target_steps = [] of Declarations::Step,
    )
      @config = @custom_attributes.transform_values { |custom| Syntax::Value.json(custom.values) }
    end
  end
end
