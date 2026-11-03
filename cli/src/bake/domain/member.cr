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
    # Members this one's `x-ref` fields name, by the field's name id.
    getter references = {} of Int32 => Member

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

    # The names joined by '.' as the model writes them, unescaped: what its
    # references name.
    def path : String
      owner_path = owner.try(&.path)

      owner_path ? "#{owner_path}.#{name}" : name
    end

    # The owners' ids and this member's own, joined by '.'; a '.' inside a
    # name is written `\.`, and a '\' as `\\`, so the id stays unambiguous.
    def full_id : String
      own = name.gsub('\\', "\\\\").gsub('.', "\\.")
      owner_id = owner.try(&.full_id)

      owner_id ? "#{owner_id}.#{own}" : own
    end

    def annotation_names : Array(String)
      annotations.map { |entry| entry[NAME].as_s }
    end

    # Replaces an annotation of the same name, unless it is multiple; returns
    # the one added.
    def add(name : String, multiple : Bool = false) : JSON::Any
      remove(name) unless multiple
      entry = JSON::Any.new({NAME => JSON::Any.new(name)})
      annotations << entry
      annotation_ids << Names.id(name)

      entry
    end

    def remove(name : String) : Nil
      annotations.reject! { |entry| entry[NAME].as_s == name }
      annotation_ids.delete(Names.id(name))
    end

    # Sets a property on every annotation with that name; false when the
    # member has none.
    def set(name : String, property : String, value : JSON::Any) : Bool
      entries = annotations.select { |existing| existing[NAME].as_s == name }
      entries.each { |entry| entry.as_h[property] = value }

      !entries.empty?
    end

    # Sets a property on this very annotation, if the member still has it.
    def set(entry : JSON::Any, property : String, value : JSON::Any) : Bool
      return false unless annotations.any?(&.as_h.same?(entry.as_h))

      entry.as_h[property] = value
      true
    end

    # What `[field ...]` filters: the member a reference names, or the
    # nearest owner of that kind.
    def related(field : String) : Member?
      id = Names.id(field)
      references[id]?.try { |target| return target }

      owner = self.owner
      while current = owner
        return current if current.kind_id == id

        owner = current.owner
      end
    end

    def self_and_descendants : Array(Member)
      [self] + children.flat_map(&.self_and_descendants)
    end

    def annotations : Array(JSON::Any)
      json[ANNOTATIONS].as_a
    end
  end
end
