module Bake::Parsing
  # Every `define` reads the same body; its kind decides what the settings
  # mean: annotation entries, layer entries, or where the model comes from.
  class DefineParser
    ANNOTATION = "annotation"
    LAYER      = "layer"
    MODEL      = "model"
    METAMODEL  = "metamodel"
    SOURCES    = {MODEL, METAMODEL}
    SRC        = "src"

    TIER     = "tier"
    LEVEL    = "level"
    AT       = "at"
    BEFORE   = "before"
    AFTER    = "after"
    ENDS     = {"first", "last"}
    RESERVED = {"min", "max", "absolutemin", "absolutemax", "global", "default"}

    def initialize(@parsers : ParserRegistry)
    end

    def parse : Array(Syntax::AnnotationDefinition) | Array(Syntax::LayerEntry) | Syntax::Source
      cursor.advance
      kind = cursor.expect_name
      return parse_source(kind) if SOURCES.includes?(kind.text)

      case kind.text
      when ANNOTATION then annotations(@parsers.configs.parse_body)
      when LAYER      then layers(@parsers.configs.parse_body)
      else                 raise Diagnostics::NotSupportedError.new(kind.position, "#{SheetParser::DEFINE} #{kind.text}")
      end
    end

    private def parse_source(kind : Token) : Syntax::Source
      if cursor.current.kind.json?
        json = cursor.advance

        return Syntax::Source.new(kind.text, kind.position, nil, Syntax::SettingValue.new(json.text, json.position))
      end

      src = nil.as(Syntax::SettingValue?)
      @parsers.configs.parse_body.each do |setting|
        raise SourceSettingError.new(setting.position, setting.name, kind.text) unless setting.name == SRC

        src = setting.values.first
      end

      raise SourceNeededError.new(kind.position, kind.text) unless src

      Syntax::Source.new(kind.text, kind.position, src, nil)
    end

    # `entity { target: type; }`: each entry is an annotation, its settings
    # its properties.
    private def annotations(settings : Array(Syntax::Setting)) : Array(Syntax::AnnotationDefinition)
      settings.map do |entry|
        raise AnnotationEntryError.new(entry.position, entry.name) unless entry.values.empty?

        Syntax::AnnotationDefinition.new(entry.name, entry.position, entry.settings)
      end
    end

    # `tier { theme { after: main; } }`, `level { override; }`.
    private def layers(settings : Array(Syntax::Setting)) : Array(Syntax::LayerEntry)
      settings.flat_map do |axis|
        raise ExpectedError.new(axis.position, "'#{TIER}' or '#{LEVEL}'", "'#{axis.name}'") unless {TIER, LEVEL}.includes?(axis.name)

        axis.settings.map { |entry| layer(axis.name, entry) }
      end
    end

    private def layer(axis : String, entry : Syntax::Setting) : Syntax::LayerEntry
      raise ReservedLayerError.new(entry.position, entry.name) if RESERVED.includes?(entry.name)

      placement = nil.as(String?)
      target = nil.as(Syntax::SettingValue?)
      entry.settings.each do |property|
        value = property.values.first? || raise PlacementValueError.new(property.position, property.name)
        case property.name
        when AT
          raise ExpectedError.new(value.position, ENDS.join(" or "), "'#{value.text}'") unless ENDS.includes?(value.text)

          placement = value.text
        when BEFORE, AFTER
          placement = property.name
          target = value
        else
          raise UnknownPlacementError.new(property.position, property.name)
        end
      end

      Syntax::LayerEntry.new(axis, entry.name, entry.position, placement, target.try(&.text), target.try(&.position))
    end

    private def cursor : TokenCursor
      @parsers.cursor
    end
  end
end
