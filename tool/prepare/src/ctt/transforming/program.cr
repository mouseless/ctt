module Ctt::Transforming
  class Program
    getter source_steps : Array(Declarations::Step)
    getter target_steps : Array(Declarations::Step)
    getter rules : Array(HistoryRule)
    getter warnings : Array(Diagnostics::Diagnostic)

    def initialize(
      @source_steps : Array(Declarations::Step),
      @rules : Array(HistoryRule),
      @warnings : Array(Diagnostics::Diagnostic),
      @custom_attributes = {} of String => Syntax::CustomAttribute,
      @target_steps = [] of Declarations::Step,
    )
    end
  end
end
