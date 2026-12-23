module Ctt::Imports::JsonSchema
  alias Shape = Hash(String, JSON::Any)

  module ShapeWriter
    def self.typed(type : String) : Shape
      {KEY_TYPE => JSON::Any.new(type)}
    end

    def self.typed(types : Array(String)) : Shape
      {KEY_TYPE => JSON::Any.new(types.map { |name| JSON::Any.new(name) })}
    end

    def self.json_typed : Shape
      typed(TYPES)
    end

    def self.enumerated(names : Array(String)) : Shape
      {KEY_ENUM => JSON::Any.new(names.map { |name| JSON::Any.new(name) })}
    end

    def self.ref(target : String) : Shape
      {KEY_REF => JSON::Any.new(target)}
    end

    def self.local(name : String) : String
      REF_LOCAL + name.split(Schemas::Schema::NAME_NESTED).join("/#{KEY_DEFS}/")
    end

    def self.marked(json : Shape = Shape.new) : Shape
      ref(MARK_DEF).merge(json)
    end

    def self.marked_any : Shape
      marked({REF_NODE_TYPE => JSON::Any.new(ANY_TYPE)})
    end

    def self.any : Shape
      ref(ANY_DEF)
    end

    def self.node(type_name : String?) : Shape
      ref(type_name.try { |name| local(name) } || NODE_DEF)
    end

    def self.any_of(members : Array(Shape)) : Shape
      return members.first if members.size == 1

      {KEY_ANY_OF => JSON::Any.new(members.map { |member| JSON::Any.new(member) })}
    end

    def self.list(item : Shape) : Shape
      typed(Schemas::Schema::TYPE_LIST).merge({KEY_ITEMS => JSON::Any.new(item)})
    end

    def self.keyed(item : Shape) : Shape
      typed(Schemas::Schema::TYPE_HASH).merge({KEY_ANY_KEY => JSON::Any.new(item)})
    end

    def self.plus(item : Shape) : Shape
      members = item[KEY_ANY_OF]?.try(&.as_a) || [JSON::Any.new(item)]

      {KEY_ANY_OF => JSON::Any.new(members + [JSON::Any.new(list(item))])}
    end

    def self.pointed(type_name : String?, relation : Attributes::Relation?) : Shape
      written = ref(relation ? REL_DEF : REF_DEF)
      type_name.try { |name| written[REF_NODE_TYPE] = JSON::Any.new(name) }
      relation.try { |held| written.merge!(held.schema_json) }

      written
    end

    def self.one_of(names : Array(String)) : Shape
      {KEY_ONE_OF => JSON::Any.new(names.map { |name| JSON::Any.new(ref(local(name))) })}
    end
  end
end
