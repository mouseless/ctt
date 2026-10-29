module Bake::Domain
  # The model's shape, read from a JSON Schema: only `$defs`, local `$ref`s,
  # `default` and the built-in annotations schema mean anything here.
  class Metamodel
    DEFS        = "$defs"
    REF         = "$ref"
    LOCAL       = "#/$defs/"
    ANNOTATIONS = "bake:annotations"
    PROPERTIES  = "properties"
    ITEMS       = "items"
    DEFAULT     = "default"
    X_REF       = "x-ref"
    FIELD       = "annotations"
    ROOT        = "(root)"

    getter root : Kind
    getter kinds : Hash(String, Kind)

    def initialize(@root : Kind, @kinds : Hash(String, Kind))
    end

    def self.from_json(json : JSON::Any) : Metamodel
      defs = json[DEFS]?.try(&.as_h?) || {} of String => JSON::Any
      names = defs.select { |_, schema| kind?(schema) }.keys.to_set
      kinds = names.to_h { |name| {name, kind(name, defs[name], names)} }

      new(kind(ROOT, json, names), kinds)
    end

    def kind(keyword : String) : Kind?
      kinds.each_value.find { |kind| kind.keyword == keyword }
    end

    def keywords : Array(String)
      kinds.each_value.map(&.keyword).to_a
    end

    private def self.kind?(schema : JSON::Any) : Bool
      properties(schema)[FIELD]?.try { |field| field[REF]?.try(&.as_s?) } == ANNOTATIONS
    end

    private def self.kind(name : String, schema : JSON::Any, names : Set(String)) : Kind
      children = [] of {String, String}
      references = {} of String => String
      defaults = {} of String => JSON::Any
      properties(schema).each do |field, property|
        property[DEFAULT]?.try { |value| defaults[field] = value }
        property[X_REF]?.try(&.as_s?).try do |target|
          raise ArgumentError.new("x-ref '#{target}' names no kind") unless names.includes?(target)

          references[field] = target
        end

        target = property[ITEMS]?.try { |items| reference(items) }
        children << {field, target} if target && names.includes?(target)
        reference(property)
      end

      Kind.new(name, children, references, defaults)
    end

    private def self.properties(schema : JSON::Any) : Hash(String, JSON::Any)
      schema[PROPERTIES]?.try(&.as_h?) || {} of String => JSON::Any
    end

    # The `$def` a schema refers to, if it refers to one in this document.
    private def self.reference(schema : JSON::Any) : String?
      ref = schema[REF]?.try(&.as_s?)
      return nil if ref.nil? || ref == ANNOTATIONS

      raise ArgumentError.new("'#{ref}' is outside the metamodel, which is not supported yet") unless ref.starts_with?(LOCAL)

      ref.lchop(LOCAL)
    end
  end
end
