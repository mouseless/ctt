module Bake::Domain
  # The tree's shape, read from a JSON Schema: only `$defs`, local `$ref`s,
  # `default`, `type` and `x-ref` mean anything here.
  class Schema
    DEFS       = "$defs"
    REF        = "$ref"
    LOCAL      = "#/$defs/"
    PROPERTIES = "properties"
    ITEMS      = "items"
    DEFAULT    = "default"
    REQUIRED   = "required"
    TYPE       = "type"
    X_REF      = "x-ref"
    ROOT       = "(root)"
    # The root as messages name it.
    ROOT_SHOWN = ":root"

    OPTIONAL = "null"
    # The only type an ID takes.
    ID_TYPE = "string"
    # A list's JSON type.
    LIST_TYPE = "array"

    getter root : Kind
    getter kinds : Hash(String, Kind)

    def initialize(@root : Kind, @kinds : Hash(String, Kind))
    end

    # `file` is where the JSON came from, for errors.
    def self.from_json(json : JSON::Any, file : String) : Schema
      external(json).try { |ref| raise ExternalRefError.new(file, ref) }

      defs = json[DEFS]?.try(&.as_h?) || {} of String => JSON::Any
      names = defs.keys.select { |name| kind?(name) }.to_set
      kinds = names.to_h { |name| {name, kind(name, defs[name], names, file)} }

      new(kind(ROOT, json, names, file), kinds)
    end

    # An error per kind declaring an ID of a type but a string, at `file`.
    def invalid_ids(file : String) : Array(Error)
      ([root] + kinds.values).compact_map do |kind|
        next unless ((kind.types[Node::ID_ATTRIBUTE]? || [] of String) - [OPTIONAL, ID_TYPE]).any?

        InvalidTypeError.new(file, kind == root ? ROOT_SHOWN : kind.keyword, Node::ID_ATTRIBUTE).as(Error)
      end
    end

    def self.empty : Schema
      new(
        Kind.new(ROOT, [] of {String, String}, {} of String => String, {} of String => JSON::Any),
        {} of String => Kind,
      )
    end

    # A kind a sheet's block names, by its keyword, added if the schema
    # lacks it.
    def define(keyword : String) : Kind
      kind(keyword) || Kind.new(
        Naming.pascal(keyword),
        [] of {String, String},
        {} of String => String,
        {} of String => JSON::Any,
      ).tap do |kind|
        @kinds[kind.name] = kind
      end
    end

    # Adds an attribute a sheet declares to a kind, by its keyword, or to the
    # root with none; a kind new to the schema is added. The tree keys the
    # attribute in camelCase. `required_at` is where a required one is
    # declared, and `default` fills a node lacking it. `node` names the kind
    # of a child node, one or, with `list`, a list of them.
    def declare(
      keyword : String?,
      name : String,
      types : Array(String),
      required_at : Position?,
      default : JSON::Any? = nil,
      mark : Bool = false,
      node : String? = nil,
      list : Bool = false,
      items : Array(String)? = nil,
    ) : Nil
      kind = keyword ? define(keyword) : root
      field = kind.field(name) || Naming.camel(name)
      children = list && node ? kind.children.reject(&.[0].==(field)) + [{field, node}] : kind.children
      nodes = node && !list ? kind.nodes.merge({field => node}) : kind.nodes
      required = required_at ? kind.required.merge({field => required_at.as(Position | String)}) : kind.required
      defaults = default ? kind.defaults.merge({field => default}) : kind.defaults
      marks = mark ? kind.marks | [field] : kind.marks - [field]
      declared = kind.copy_with(
        fields: kind.fields | [field],
        types: kind.types.merge({field => types}),
        required: required,
        defaults: defaults,
        marks: marks,
        children: children,
        nodes: nodes,
        items: items ? kind.items.merge({field => items}) : kind.items.reject(field),
      )
      keyword ? (@kinds[declared.name] = declared) : (@root = declared)
    end

    def kind(keyword : String) : Kind?
      kinds.each_value.find { |kind| kind.keyword == keyword }
    end

    def keywords : Array(String)
      kinds.each_value.map(&.keyword).to_a
    end

    # Every `$def` is a kind, but the language's own, named with a `$`.
    private def self.kind?(name : String) : Bool
      !name.starts_with?('$')
    end

    private def self.kind(name : String, schema : JSON::Any, names : Set(String), file : String) : Kind
      children = [] of {String, String}
      nodes = {} of String => String
      references = {} of String => String
      defaults = {} of String => JSON::Any
      types = {} of String => Array(String)
      items = {} of String => Array(String)
      properties(schema).each do |field, property|
        property[DEFAULT]?.try { |value| defaults[field] = value }
        property[TYPE]?.try { |type| types[field] = type.as_a?.try(&.compact_map(&.as_s?)) || [type.as_s? || next] }
        property[X_REF]?.try(&.as_s?).try do |target|
          raise UnknownRefKindError.new(target) unless names.includes?(target)

          references[field] = target
        end

        target = property[ITEMS]?.try { |item| reference(item) }
        children << {field, target} if target && names.includes?(target)
        property[ITEMS]?.try { |item| item[TYPE]? }.try { |type| items[field] = type.as_a?.try(&.compact_map(&.as_s?)) || [type.as_s? || next] }
        # A list's default is always empty.
        defaults[field] = JSON::Any.new([] of JSON::Any) if items.has_key?(field)
        reference(property).try { |single| nodes[field] = single if names.includes?(single) }
      end

      listed = schema[REQUIRED]?.try(&.as_a?) || [] of JSON::Any
      required = listed.compact_map(&.as_s?).to_h { |field| {field, file.as(Position | String)} }

      Kind.new(name, children, references, defaults, properties(schema).keys, types, required, nodes: nodes, items: items)
    end

    private def self.properties(schema : JSON::Any) : Hash(String, JSON::Any)
      schema[PROPERTIES]?.try(&.as_h?) || {} of String => JSON::Any
    end

    # The first `$ref` anywhere in the document that points outside it.
    private def self.external(json : JSON::Any) : String?
      if object = json.as_h?
        ref = object[REF]?.try(&.as_s?)
        return ref if ref && !ref.starts_with?(LOCAL)

        object.each_value { |value| external(value).try { |found| return found } }
      elsif array = json.as_a?
        array.each { |value| external(value).try { |found| return found } }
      end

      nil
    end

    # The `$def` a schema refers to, if it refers to one; every `$ref` is
    # local by now.
    private def self.reference(schema : JSON::Any) : String?
      ref = schema[REF]?.try(&.as_s?)
      return nil unless ref

      ref.lchop(LOCAL)
    end
  end
end
