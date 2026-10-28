module Bake::Loading
  # A run's settings: config blocks in import order, the last one winning, over
  # defaults relative to the entry sheet's folder.
  class Settings
    MODEL         = "model"
    OUT           = "out"
    EMIT          = "emit"
    ORDER         = "order"
    DEFAULT_MODEL = "model.json"
    DEFAULT_OUT   = ".baked"
    NAMES         = [MODEL, OUT, EMIT, ORDER]

    getter model : Path
    getter output : Path
    getter emit = Set(String).new
    getter model_value : Syntax::SettingValue?
    getter orders = {} of String => Syntax::OrderSpec

    def initialize(settings : Array({Syntax::Setting, Path}), folder : Path)
      @model = folder / DEFAULT_MODEL
      @output = folder / DEFAULT_OUT
      settings.each { |setting, base| apply(setting, base) }
    end

    private def apply(setting : Syntax::Setting, base : Path) : Nil
      case setting.name
      when MODEL
        @model_value = setting.values.first
        @model = base / setting.values.first.text
      when OUT
        @output = base / setting.values.first.text
      when EMIT
        setting.values.each { |value| check_emit(value) }
        @emit = setting.values.map(&.text).to_set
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

    private def check_emit(value : Syntax::SettingValue) : Nil
      return if OPT_IN_FILES.has_key?(value.text)

      raise Diagnostics::SheetError.new(value.position, "unknown emit '#{value.text}'#{Diagnostics::Hint.for(value.text, OPT_IN_FILES.keys)}")
    end
  end
end
