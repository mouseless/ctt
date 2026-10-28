require "levenshtein"

module Bake
  # A run's settings: config blocks in import order, the last one winning, over
  # defaults relative to the entry sheet's folder.
  class Settings
    MODEL         = "model"
    OUT           = "out"
    EMIT          = "emit"
    DEFAULT_MODEL = "model.json"
    DEFAULT_OUT   = ".baked"
    NAMES         = [MODEL, OUT, EMIT]
    HINT_DISTANCE = 2

    getter model : Path
    getter output : Path
    getter emit = Set(String).new
    getter model_value : SettingValue?

    def initialize(settings : Array({Setting, Path}), folder : Path)
      @model = folder / DEFAULT_MODEL
      @output = folder / DEFAULT_OUT
      settings.each { |setting, base| apply(setting, base) }
    end

    private def apply(setting : Setting, base : Path) : Nil
      case setting.name
      when MODEL
        @model_value = setting.values.first
        @model = base / setting.values.first.text
      when OUT
        @output = base / setting.values.first.text
      when EMIT
        setting.values.each { |value| check_emit(value) }
        @emit = setting.values.map(&.text).to_set
      else
        raise SheetError.new(setting.position, "unknown setting '#{setting.name}'#{hint(setting.name, NAMES)}")
      end
    end

    private def check_emit(value : SettingValue) : Nil
      return if OPT_IN_FILES.has_key?(value.text)

      raise SheetError.new(value.position, "unknown emit '#{value.text}'#{hint(value.text, OPT_IN_FILES.keys)}")
    end

    private def hint(name : String, candidates : Array(String)) : String
      match = Levenshtein.find(name, candidates, HINT_DISTANCE)
      match ? "; did you mean '#{match}'?" : ""
    end
  end
end
