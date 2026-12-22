module Ctt::Transforming
  class Program
    getter source_declarations : Array(Declarations::Declaration)
    getter target_declarations : Array(Declarations::Declaration)
    getter rules : Array(HistoryRule)
    getter warnings : Array(Diagnostics::Diagnostic)
    getter source_error_rules : Array(Syntax::Rule)
    getter target_error_rules : Array(Syntax::Rule)

    def initialize(
      @source_declarations : Array(Declarations::Declaration),
      @rules : Array(HistoryRule),
      @warnings : Array(Diagnostics::Diagnostic),
      @custom_attributes = {} of String => Syntax::CustomAttribute,
      @target_declarations = [] of Declarations::Declaration,
      @source_error_rules = [] of Syntax::Rule,
      @target_error_rules = [] of Syntax::Rule,
    )
    end
  end
end
