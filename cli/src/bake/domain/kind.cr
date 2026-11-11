module Bake::Domain
  # A `$def` of the schema; `children` are its fields listing other kinds,
  # `nodes` its fields holding one child node, by kind, `references` its
  # fields holding another node's ref ID (a ref), by the kind it points at,
  # `defaults` fill missing
  # required fields on load, `fields` are every property it declares,
  # `types` the JSON Schema types of those that say, and `required` the
  # fields a node must hold by the run's end, each with where it's declared:
  # a sheet's position, or a schema file. `marks` are the fields that are
  # marks. `items` are its lists of primitives, each with its items' types.
  record Kind, name : String, children : Array({String, String}), references : Hash(String, String),
    defaults : Hash(String, JSON::Any), fields : Array(String) = [] of String,
    types : Hash(String, Array(String)) = {} of String => Array(String),
    required : Hash(String, Position | String) = {} of String => Position | String,
    marks : Array(String) = [] of String, nodes : Hash(String, String) = {} of String => String,
    items : Hash(String, Array(String)) = {} of String => Array(String) do
    # The field a sheet's name means: `is-public` is `isPublic`.
    def field(name : String) : String?
      fields.find { |field| Naming.key(field) == Naming.key(name) }
    end

    def mark?(name : String) : Bool
      field(name).try { |found| marks.includes?(found) } || false
    end

    # The kind of the child nodes a field holds, one or a list.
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

    def keyword : String
      Naming.kebab(name)
    end
  end
end
