module Bake::Domain
  # A member of a kind, wrapping its own JSON object: edits change the JSON,
  # which is what the model exports.
  class Member
    NAME        = "name"
    ANNOTATIONS = "annotations"

    getter kind : Kind
    getter json : Hash(String, JSON::Any)
    getter owner : Member?
    getter children = [] of Member
    getter name_id : Int32
    getter kind_id : Int32
    getter annotation_ids : Array(Int32)
    # The member's place in the model, so candidates keep the model's order.
    property index = 0

    def initialize(@kind : Kind, @json : Hash(String, JSON::Any), @owner : Member? = nil)
      @name_id = Names.id(name)
      @kind_id = Names.id(kind.keyword)
      @annotation_ids = annotation_names.map { |existing| Names.id(existing) }
    end

    def name : String
      json[NAME].as_s
    end

    def label : String
      "#{kind.keyword} #{full_id}"
    end

    # The owners' ids and this member's own, joined by '.'.
    def full_id : String
      owner_id = owner.try(&.full_id)
      owner_id ? "#{owner_id}.#{name}" : name
    end

    def annotation_names : Array(String)
      annotations.map { |entry| entry[NAME].as_s }
    end

    def add(name : String) : Nil
      remove(name)
      annotations << JSON::Any.new({NAME => JSON::Any.new(name)})
      annotation_ids << Names.id(name)
    end

    def remove(name : String) : Nil
      annotations.reject! { |entry| entry[NAME].as_s == name }
      annotation_ids.delete(Names.id(name))
    end

    def self_and_descendants : Array(Member)
      [self] + children.flat_map(&.self_and_descendants)
    end

    private def annotations : Array(JSON::Any)
      json[ANNOTATIONS].as_a
    end
  end
end
