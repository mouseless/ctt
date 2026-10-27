require "levenshtein"
require "yaml"

module Bake
  class Project
    FILE        = "Bakefile.yml"
    RULES       = "rules"
    MODEL       = "model"
    OUT         = "out"
    EMIT        = "emit"
    SETTINGS    = [RULES, MODEL, OUT, EMIT]
    EMPTY_MODEL = "{}"

    getter rules : Array(String)
    getter model : String?
    getter output : String?
    getter emit : Set(String)

    def initialize(@rules : Array(String), @model : String?, @output : String?, @emit : Set(String))
    end

    def self.find(start : String = Dir.current) : Project?
      dir = Path[start].expand
      loop do
        file = dir / FILE
        return load(file, relative_to: start) if File.exists?(file)
        return nil if dir.parent == dir
        dir = dir.parent
      end
    end

    def self.load(file : Path, relative_to : String = Dir.current) : Project
      shown = file.expand.relative_to(Path[relative_to].expand).to_posix.to_s
      settings = YAML.parse(File.read(file)).as_h? || raise ConfigError.new(shown, "expected a mapping of settings")
      settings.each_key { |key| check_setting(key.to_s, shown) }
      base = file.expand.parent
      emit = strings(settings, EMIT, shown).to_set
      check_emit(emit, shown)

      new(
        rules: strings(settings, RULES, shown).map { |path| resolve(base, path) },
        model: string(settings, MODEL, shown).try { |path| resolve(base, path) },
        output: string(settings, OUT, shown).try { |path| resolve(base, path) },
        emit: emit,
      )
    end

    def self.check_emit(emit : Set(String), shown : String) : Nil
      unknown = emit - OPT_IN_FILES.keys.to_set
      return if unknown.empty?

      raise ConfigError.new(shown, "unknown emit '#{unknown.first}'#{hint(unknown.first, OPT_IN_FILES.keys)}")
    end

    def override(rules : Array(String), model : String?, output : String?, emit : Set(String)?) : Project
      Project.new(
        rules: rules.empty? ? @rules : rules,
        model: model || @model,
        output: output || @output,
        emit: emit || @emit,
      )
    end

    def run(relative_to : String = Dir.current) : Run
      model_json = model.try { |path| File.read(path) } || EMPTY_MODEL

      Bake.run(SheetFiles.read(rules, relative_to), JSON.parse(model_json))
    end

    private def self.check_setting(key : String, shown : String) : Nil
      return if SETTINGS.includes?(key)

      raise ConfigError.new(shown, "unknown setting '#{key}'#{hint(key, SETTINGS)}")
    end

    private def self.hint(name : String, candidates : Array(String)) : String
      match = Levenshtein.find(name, candidates)
      match ? "; did you mean '#{match}'?" : ""
    end

    private def self.strings(settings : Hash(YAML::Any, YAML::Any), key : String, shown : String) : Array(String)
      value = settings[YAML::Any.new(key)]?
      return [] of String unless value
      items = value.as_a? || raise ConfigError.new(shown, "'#{key}' must be a list")

      items.map { |item| item.as_s? || raise ConfigError.new(shown, "'#{key}' must be a list of strings") }
    end

    private def self.string(settings : Hash(YAML::Any, YAML::Any), key : String, shown : String) : String?
      value = settings[YAML::Any.new(key)]?
      return nil unless value

      value.as_s? || raise ConfigError.new(shown, "'#{key}' must be a string")
    end

    private def self.resolve(base : Path, path : String) : String
      (base / path).to_s
    end
  end
end
