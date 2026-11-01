require "../diagnostics/collecting"

module Bake::Loading
  # A run's settings: config blocks in import order, the last one winning.
  class Settings
    include Diagnostics::Collecting

    ORDER = "order"
    NAMES = [ORDER]

    getter orders = {} of String => Syntax::OrderSpec

    def initialize(settings : Array({Syntax::Setting, Path}))
      settings.each { |setting, _| checking { apply(setting) } }
    end

    private def apply(setting : Syntax::Setting) : Nil
      case setting.name
      when ORDER
        setting.settings.each { |target| checking { apply_order(target) } }
      else
        raise UnknownSettingError.new(setting.position, setting.name)
      end
    end

    private def apply_order(target : Syntax::Setting) : Nil
      unless Parsing::SheetParser::TARGETS.includes?(target.name)
        raise UnknownTargetError.new(target.position, target.name)
      end

      value = target.values.first
      Parsing::OrderParser.spec(value.text, value.position).try { |spec| @orders[target.name] = spec }
    end
  end
end
