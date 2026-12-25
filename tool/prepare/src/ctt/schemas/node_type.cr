module Ctt::Schemas
  class NodeType
    @inline_id : Int32? = nil
    @keys_by_name = {} of String => String?
    @keys = Sheets::NameMemo(String?, 64).new
    @named = Sheets::NameMemo(Attributes::Attribute?, 64).new
    @held = Sheets::NameMemo(Attributes::Attribute?, 64).new
    @placed = Sheets::NameMemo(Int32, 64).new
    @places = {} of String => Int32
    @keys_placed = [] of String

    getter name : String
    getter id_name : String
    getter attributes : Hash(String, Attributes::Attribute)
    getter exact : Bool
    getter family_ids : Set(Int32)

    def_equals_and_hash @name, @id_name, @attributes, @exact

    getter keyword : String = ""
    getter keyword_id : Int32 = 0
    getter child_keys : Array(String) = [] of String
    getter refs : Array(Attributes::Attribute) { attributes.values.select(&.attribute_type.ref?) }
    getter defaults : Array(Attributes::Attribute) do
      attributes.values.select { |held| held.default && held.required? && held.key != id_attribute_key }
    end
    getter? gives_roles : Bool { attributes.each_value.any? { |held| !held.relation.try(&.role).nil? } }

    def initialize(
      @name : String, @id_name : String,
      @attributes : Hash(String, Attributes::Attribute) = {} of String => Attributes::Attribute,
      @exact : Bool = false,
      @family_ids : Set(Int32) = Set(Int32).new,
    )
      @keyword = @exact ? @name : @name.naming.kebab
      @keyword_id = keyword.naming.id
      words = keyword.split(Schema::NAME_NESTED)
      @inline_id = words.last.naming.id if words.size > 1
      @child_keys = @attributes.compact_map { |attribute_key, attribute| attribute_key if attribute.holds_children? }
    end

    def copy_with(
      name : String = @name, id_name : String = @id_name,
      attributes : Hash(String, Attributes::Attribute) = @attributes,
      exact : Bool = @exact,
      family_ids : Set(Int32) = @family_ids,
    ) : NodeType
      NodeType.new(name, id_name, attributes, exact, family_ids)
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

    def attribute_key(name : String) : String?
      @keys.fetch(name) do
        @keys_by_name.fetch(name) do
          @keys_by_name[name] = attributes.has_key?(name) ? name : attributes.each_key.find(&.naming.same?(name))
        end
      end
    end

    def place(attribute_key : String) : Int32
      @placed.fetch(attribute_key) do
        @places[attribute_key] ||= begin
          @keys_placed << attribute_key

          @keys_placed.size - 1
        end
      end
    end

    def key_at(place : Int32) : String
      @keys_placed[place]
    end

    def check_name(name : String, at : Position) : Nil
      return if attributes.has_key?(name)

      keys = attributes.each_key.select(&.naming.same?(name)).to_a
      raise Attributes::AmbiguousNameError.new(at, name, keyword, keys) if keys.size > 1
    end

    def attribute(attribute_key : String) : Attributes::Attribute?
      @held.fetch(attribute_key) { attributes[attribute_key]? }
    end

    def single?(attribute_key : String) : Bool
      attribute(attribute_key).try(&.collection.single?) || false
    end

    def attribute_named(name : String) : Attributes::Attribute?
      @named.fetch(name) { attribute_key(name).try { |found| attributes[found] } }
    end

    def attribute_named(name : String, exact : Bool) : Attributes::Attribute?
      exact ? attributes[name]? : attribute_named(name)
    end

    def attribute_names : Array(String)
      attributes.keys.map { |attribute_key| attribute_key.naming.kebab }
    end

    def named_inline?(name : String) : Bool
      inline_id = @inline_id || return false

      inline_id == name.naming.id
    end
  end
end
