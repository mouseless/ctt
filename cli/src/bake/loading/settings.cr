module Bake::Loading
  # A run's settings: config blocks in import order, the last one winning.
  class Settings
    ORDER = "order"
    NAMES = [ORDER]

    getter orders = {} of String => Syntax::OrderSpec

    def initialize(settings : Array({Syntax::Setting, Path}))
      settings.each { |setting, _| apply(setting) }
    end

    private def apply(setting : Syntax::Setting) : Nil
      case setting.name
      when ORDER
        setting.settings.each { |target| apply_order(target) }
      else
        raise Diagnostics::SheetError.new(setting.position, "unknown setting '#{setting.name}'#{Diagnostics::Hint.for(setting.name, NAMES)}")
      end
    end

    private def apply_order(target : Syntax::Setting) : Nil
      unless Parsing::SheetParser::TARGETS.includes?(target.name)
        raise Diagnostics::SheetError.new(target.position, "unknown target '#{target.name}'#{Diagnostics::Hint.for(target.name, Parsing::SheetParser::TARGETS)}")
      end

      value = target.values.first
      Parsing::OrderParser.spec(value.text, value.position).try { |spec| @orders[target.name] = spec }
    end
  end
end
