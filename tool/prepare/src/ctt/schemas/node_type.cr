module Ctt::Schemas
  record NodeType,
    name : String,
    id_name : String,
    attributes : Hash(String, Attributes::Attribute) = {} of String => Attributes::Attribute,
    exact : Bool = false,
    family_ids : Set(Int32) = Set(Int32).new do
    def_equals_and_hash @name, @id_name, @attributes, @exact

    getter keyword_id : Int32 = 0

    def initialize(
      @name : String, @id_name : String,
      @attributes : Hash(String, Attributes::Attribute) = {} of String => Attributes::Attribute,
      @exact : Bool = false,
      @family_ids : Set(Int32) = Set(Int32).new,
    )
      @keyword_id = keyword.naming.id
    end

    def member_of?(family_id : Int32) : Bool
      @family_ids.includes?(family_id)
    end

    def id_attribute_key : String?
      attribute_key(id_name)
    end

    def id_key : String
      value_key(id_name)
    end

    def value_key(name : String) : String
      attribute_key(name) || name.naming.camel
    end

    def given_id(values : Hash(String, Trees::Value)) : String?
      attribute_key = id_attribute_key || return nil

      values[attribute_key]?.try(&.as_s?)
    end

    def id?(name : String) : Bool
      name.naming.same?(id_name)
    end

    @keys_by_name = {} of String => String?

    def attribute_key(name : String) : String?
      @keys_by_name.fetch(name) do
        @keys_by_name[name] = attributes.has_key?(name) ? name : attributes.each_key.find(&.naming.same?(name))
      end
    end

    def check_name(name : String, at : Position) : Nil
      return if attributes.has_key?(name)

      keys = attributes.each_key.select(&.naming.same?(name)).to_a
      raise Attributes::AmbiguousNameError.new(at, name, keyword, keys) if keys.size > 1
    end

    def attribute(attribute_key : String) : Attributes::Attribute?
      attributes[attribute_key]?
    end

    def single?(attribute_key : String) : Bool
      attribute(attribute_key).try(&.collection.single?) || false
    end

    def attribute_named(name : String) : Attributes::Attribute?
      attribute_key(name).try { |found| attributes[found] }
    end

    def attribute_named(name : String, exact : Bool) : Attributes::Attribute?
      exact ? attributes[name]? : attribute_named(name)
    end

    def attribute_names : Array(String)
      attributes.keys.map { |attribute_key| attribute_key.naming.kebab }
    end

    def keyword : String
      exact ? name : name.naming.kebab
    end

    def named_inline?(name : String) : Bool
      words = keyword.split(Schema::NAME_NESTED)
      words.size > 1 && words.last.naming.same?(name)
    end
  end
end
