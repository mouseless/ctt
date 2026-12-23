module Ctt::Functions
  class MissingItems
    LIST = "the list"

    record Missing, position : Position, item : String, moved : String?, listed : Bool

    @found = [] of Missing

    getter warnings = [] of Diagnostics::Diagnostic

    def report(position : Position, item : String, moved : String?, listed : Bool) : Nil
      @found << Missing.new(position, item, moved, listed)
    end

    def settle(declaration : Declarations::Declaration, node : Trees::Node) : Nil
      return if @found.empty?
      return @found.clear if declaration.rule.allows?(MissingItemError::CODE)

      @found.each do |missing|
        list = missing.listed ? LIST : "'#{declaration.name}'"
        error = MissingItemError.new(missing.position, missing.item, list, node, missing.moved)
        @warnings << error.diagnostic.copy_with(severity: Diagnostics::Diagnostic::SEVERITY_WARNING)
      end
      @found.clear
    end
  end
end
