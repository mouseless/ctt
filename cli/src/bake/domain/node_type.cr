module Bake::Domain
  # A `$def` of the schema; `children` are its fields listing other node types,
  # `nodes` its fields holding one child node, by node type, `references` its fields
  # holding another node's ref ID (a ref), by the node type it points at, `defaults`
  # fill missing required fields on load, `fields` are every property it
  # declares, `types` the JSON Schema types of those that say, and `required`
  # the fields a node must hold by the run's end, each with where it's declared:
  # a sheet's position, or a schema file. `marks` are the fields that are marks.
  # `items` are its lists of primitives, each with its items' types. `id_name`
  # is the attribute holding a node's ID, as a sheet names it.
  record NodeType, name : String, children : Array({String, String}), references : Hash(String, String),
    defaults : Hash(String, JSON::Any), id_name : String, fields : Array(String) = [] of String,
    types : Hash(String, Array(String)) = {} of String => Array(String),
    required : Hash(String, Position | String) = {} of String => Position | String,
    marks : Array(String) = [] of String, nodes : Hash(String, String) = {} of String => String,
    items : Hash(String, Array(String)) = {} of String => Array(String) do
    # The field holding a node's ID, if the node type declares it.
    def id_field : String?
      field(id_name)
    end

    # The key a node's ID goes under, declared or not.
    def id_key : String
      id_field || Naming.camel(id_name)
    end

    # A node's given ID in its JSON; none where the node type declares no ID, or
    # the node lacks one.
    def given_id(json : Hash(String, JSON::Any)) : String?
      field = id_field || return nil

      json[field]?.try(&.as_s?)
    end

    # Whether a sheet's name is the ID attribute.
    def id?(name : String) : Bool
      Naming.key(name) == Naming.key(id_name)
    end

    # Each name found once: matching asks for one on nearly every node.
    @fields_by_name = FieldCache.new

    # The field a sheet's name means: `is-public` is `isPublic`.
    def field(name : String) : String?
      @fields_by_name.found.fetch(name) do
        @fields_by_name.found[name] = fields.find { |field| Naming.key(field) == Naming.key(name) }
      end
    end

    def mark?(name : String) : Bool
      field(name).try { |found| marks.includes?(found) } || false
    end

    # The node type of the child nodes a field holds, one or a list.
    def held(field : String) : String?
      nodes[field]? || children.find(&.[0].==(field)).try(&.[1])
    end

    # Whether a field holds a list of child nodes.
    def list?(field : String) : Bool
      children.any?(&.[0].==(field))
    end

    # Whether the attribute holds child nodes, one or a list.
    def node?(name : String) : Bool
      field(name).try { |found| held(found) } ? true : false
    end

    # What a field holding a value, not a node, holds, as a message names it,
    # and whether it's a list: `{"a mark", false}`, `{"a list of strings",
    # true}`; nil for a child node, a ref, or a type a message can't name.
    def value(field : String) : {String, Bool}?
      return nil if held(field) || references.has_key?(field)

      list = items.has_key?(field)
      return {list ? "a list of marks" : "a mark", list} if marks.includes?(field)

      json_types = (list ? items[field] : types[field]?) || return nil
      primitive = json_types.find(&.!=(Schema::OPTIONAL)) || return nil

      {list ? "a list of #{primitive}s" : Naming.article(primitive), list}
    end

    # Whether `.x` tests the field: a mark, a child node or a ref, not
    # primitive data.
    def extension?(field : String) : Bool
      marks.includes?(field) || !held(field).nil? || references.has_key?(field)
    end

    def keyword : String
      Naming.kebab(name)
    end
  end
end
