module Ctt::Domain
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

    @fields_by_name = FieldCache.new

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

    def collection?(field : String) : Bool
      items.has_key?(field)
    end

    def node?(name : String) : Bool
      field(name).try { |found| held(found) } ? true : false
    end

    def value(field : String) : {String, Bool}?
      return nil unless holds_values?(field)

      list = collection?(field)
      several = "a #{hash?(field) ? "hash" : "list"} of"
      return {list ? "#{several} marks" : "a mark", list} if marks.includes?(field)

      json_types = (list ? items[field] : types[field]?) || return nil
      primitive = json_types.find(&.!=(Schema::TYPE_NULL)) || return nil

      {list ? "#{several} #{primitive}s" : Naming.article(primitive), list}
    end

    def holds_values?(field : String) : Bool
      held(field).nil? && !references.has_key?(field)
    end

    def extension?(field : String) : Bool
      marks.includes?(field) || !held(field).nil? || references.has_key?(field)
    end

    def values_in(field : String, value : JSON::Any) : Array(JSON::Any)?
      hash?(field) ? value.as_h?.try(&.values) : value.as_a?
    end

    def declared_types(field : String) : Array(String)
      (items[field]? || types[field]? || [] of String) - [Schema::TYPE_NULL]
    end

    def attribute_names : Array(String)
      fields.map { |field| Naming.kebab(field) }
    end

    def keyword : String
      exact ? name : Naming.kebab(name)
    end

    def named_inline?(name : String) : Bool
      words = keyword.split(Schema::NAME_NESTED)
      words.size > 1 && Naming.same?(words.last, name)
    end
  end
end
