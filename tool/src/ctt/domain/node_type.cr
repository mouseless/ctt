module Ctt::Domain
  # A `$def` of the schema; `children` are its fields listing other node types,
  # `nodes` its fields holding one child node, by node type, `references` its fields
  # holding another node's ref ID (a ref), by the node type it points at, `defaults`
  # fill missing required fields on load, `fields` are every property it
  # declares, `types` the JSON Schema types of those that say, and `required`
  # the fields a node must hold by the run's end, each with where it's declared:
  # a sheet's position, or a schema file. `items` are its lists of primitives,
  # each with its items' types, and `hashes` those of its collections that are
  # hashes. `id_name` is the attribute holding a node's ID, as a sheet names it.
  # `exact`: named in backticks, its keyword its name as written.
  record NodeType, name : String, children : Array({String, String}), references : Hash(String, String),
    defaults : Hash(String, JSON::Any), id_name : String, fields : Array(String) = [] of String,
    types : Hash(String, Array(String)) = {} of String => Array(String),
    required : Hash(String, Position | String) = {} of String => Position | String,
    marks : Array(String) = [] of String, nodes : Hash(String, String) = {} of String => String,
    items : Hash(String, Array(String)) = {} of String => Array(String),
    hashes : Array(String) = [] of String, exact : Bool = false do
    def id_field : String?
      field(id_name)
    end

    def id_key : String
      field_key(id_name)
    end

    # The JSON key a name stands for: its field, or the name camel-cased
    # for one it doesn't declare.
    def field_key(name : String) : String
      field(name) || Naming.camel(name)
    end

    def given_id(json : Hash(String, JSON::Any)) : String?
      field = id_field || return nil

      json[field]?.try(&.as_s?)
    end

    def id?(name : String) : Bool
      Naming.same?(name, id_name)
    end

    # Each name found once: matching asks for one on nearly every node.
    @fields_by_name = FieldCache.new

    # The field a sheet's name means: `is-public` is `isPublic`.
    def field(name : String) : String?
      @fields_by_name.found.fetch(name) do
        @fields_by_name.found[name] = fields.find { |field| Naming.same?(field, name) }
      end
    end

    def mark?(name : String) : Bool
      field(name).try { |found| marks.includes?(found) } || false
    end

    def held(field : String) : String?
      nodes[field]? || children.find(&.[0].==(field)).try(&.[1])
    end

    def list?(field : String) : Bool
      children.any?(&.[0].==(field))
    end

    def hash?(field : String) : Bool
      hashes.includes?(field)
    end

    def node?(name : String) : Bool
      field(name).try { |found| held(found) } ? true : false
    end

    # What a field holding a value, not a node, holds, as a message names it,
    # and whether it's a list: `{"a mark", false}`, `{"a list of strings",
    # true}`; nil for a child node, a ref, or a type a message can't name.
    def value(field : String) : {String, Bool}?
      return nil unless holds_values?(field)

      list = items.has_key?(field)
      several = "a #{hash?(field) ? "hash" : "list"} of"
      return {list ? "#{several} marks" : "a mark", list} if marks.includes?(field)

      json_types = (list ? items[field] : types[field]?) || return nil
      primitive = json_types.find(&.!=(Schema::NULL_TYPE)) || return nil

      {list ? "#{several} #{primitive}s" : Naming.article(primitive), list}
    end

    def holds_values?(field : String) : Bool
      held(field).nil? && !references.has_key?(field)
    end

    # Whether `.x` tests the field: a mark, a child node or a ref, not
    # primitive data.
    def extension?(field : String) : Bool
      marks.includes?(field) || !held(field).nil? || references.has_key?(field)
    end

    # What a collection `field` holds in its `value`: a hash's values or a
    # list's items; nil when the value is neither.
    def values_in(field : String, value : JSON::Any) : Array(JSON::Any)?
      hash?(field) ? value.as_h?.try(&.values) : value.as_a?
    end

    # A field's types, its items' for a list, but the `null` making it
    # optional.
    def declared_types(field : String) : Array(String)
      (items[field]? || types[field]? || [] of String) - [Schema::NULL_TYPE]
    end

    # Its attributes, as sheets name them.
    def attribute_names : Array(String)
      fields.map { |field| Naming.kebab(field) }
    end

    def keyword : String
      exact ? name : Naming.kebab(name)
    end
  end
end
