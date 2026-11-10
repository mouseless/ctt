module Bake::Domain
  # One annotation on a node: its name as the tree keys it, that name's
  # id, and its properties, the live object an edit changes.
  record Annotation, name : String, id : Int32, properties : Hash(String, JSON::Any)

  # A node of a kind, wrapping its own JSON object: edits change the JSON,
  # which is what the tree exports. A child node in a single attribute,
  # `attribute`, has no ID: it's known by its owner and that attribute.
  class Node
    NAME        = "id"
    ANNOTATIONS = "$annotations"

    getter kind : Kind
    getter json : Hash(String, JSON::Any)
    getter owner : Node?
    # The owner's key holding this node, for one in a single attribute.
    getter attribute : String?
    getter children = [] of Node
    getter name_id : Int32
    getter kind_id : Int32
    getter annotations : Array(Annotation)
    # The node's place in the tree, so candidates keep the tree's order.
    property index = 0
    # Nodes this one's `x-ref` fields name, by the field's name id.
    getter references = {} of Int32 => Node
    # False once a rule renews or clears it: its owner no longer holds it.
    property? attached = true

    def initialize(@kind : Kind, @json : Hash(String, JSON::Any), @owner : Node? = nil, @attribute : String? = nil)
      @name_id = Names.id(name)
      @kind_id = Names.id(kind.keyword)
      @annotations = read_annotations
    end

    # Its ID; a node in a single attribute has none.
    def name : String
      json[NAME]?.try(&.as_s?) || ""
    end

    # `type Order`; a node in a single attribute is its owner's part,
    # `type Order::ui-route`.
    def label : String
      in_attribute { |owner, attribute| return "#{owner.label}::#{attribute}" }

      "#{kind.keyword} #{ref_id}"
    end

    # The names joined by '.' as the tree writes them, unescaped: what its
    # references name.
    def path : String
      in_attribute { |owner, attribute| return "#{owner.path}::#{attribute}" }
      owner_path = owner.try(&.path)

      owner_path ? "#{owner_path}.#{name}" : name
    end

    # The owners' ids and this node's own, joined by '.'; a '.' inside a
    # name is written `\.`, and a '\' as `\\`, so the id stays unambiguous.
    # A node in a single attribute is its owner's, `Order::ui-route`.
    def ref_id : String
      in_attribute { |owner, attribute| return "#{owner.ref_id}::#{attribute}" }
      own = name.gsub('\\', "\\\\").gsub('.', "\\.")
      owner_id = owner.try(&.ref_id)

      owner_id ? "#{owner_id}.#{own}" : own
    end

    # The child node an attribute holds, by a sheet's name.
    def child(name : String) : Node?
      key = field_key(name)

      children.find { |child| child.attribute == key }
    end

    private def in_attribute(& : Node, String ->) : Nil
      attribute = self.attribute || return
      owner = self.owner || return

      yield owner, Naming.kebab(attribute)
    end

    def annotation_names : Array(String)
      annotations.map(&.name)
    end

    def annotated?(id : Int32) : Bool
      annotations.any? { |entry| entry.id == id }
    end

    def annotations(id : Int32) : Array(Annotation)
      annotations.select { |entry| entry.id == id }
    end

    # Replaces an annotation of the same name, unless it is multiple; returns
    # the one added.
    def add(name : String, multiple : Bool = false) : Annotation
      remove(name) unless multiple
      added = Annotation.new(name, Names.id(name), {} of String => JSON::Any)
      stored = JSON::Any.new(added.properties)
      map = (json[ANNOTATIONS] ||= JSON::Any.new({} of String => JSON::Any)).as_h
      map[name] = multiple ? JSON::Any.new(list(map[name]?) << stored) : stored
      annotations << added

      added
    end

    def remove(name : String) : Nil
      remove(name) { true }
    end

    # Drops the instances of the annotation the block picks; returns them.
    def remove(name : String, & : Annotation -> Bool) : Array(Annotation)
      id = Names.id(name)
      dropped = annotations(id).select { |entry| yield entry }
      annotations.reject! { |entry| dropped.includes?(entry) }
      map = json[ANNOTATIONS]?.try(&.as_h) || return dropped
      map.each_key.select { |key| Names.id(key) == id }.to_a.each do |key|
        left = list(map[key]).reject { |item| dropped.any?(&.properties.same?(item.as_h)) }
        left.empty? ? map.delete(key) : (map[key] = map[key].as_a? ? JSON::Any.new(left) : left.first)
      end
      json.delete(ANNOTATIONS) if map.empty?

      dropped
    end

    # Edits a property on the instances the block picks; returns them.
    def edit(name : String, property : String, value : JSON::Any, & : Annotation -> Bool) : Array(Annotation)
      found = annotations(Names.id(name)).select { |entry| yield entry }
      found.each { |entry| entry.properties[Naming.camel(property)] = value }

      found
    end

    # Whether the tree holds the annotation as a list, every add kept.
    def multiple?(name : String) : Bool
      !json[ANNOTATIONS]?.try(&.[name]?).try(&.as_a?).nil?
    end

    # Edits a property on this very annotation, if the node still has it.
    def edit(entry : Annotation, property : String, value : JSON::Any) : Bool
      return false unless annotations.any?(&.properties.same?(entry.properties))

      entry.properties[Naming.camel(property)] = value
      true
    end

    # Edits one of the node's fields, by a sheet's name; `none` leaves it
    # out of the tree.
    def edit_field(name : String, value : JSON::Any) : Nil
      key = field_key(name)
      if value.raw.nil?
        json.delete(key)
      else
        json[key] = value
      end
    end

    # A field's value, by a sheet's name; nil when the node has none.
    def field(name : String) : JSON::Any?
      json[field_key(name)]?.try { |value| value unless value.raw.nil? }
    end

    private def field_key(name : String) : String
      kind.field(name) || Naming.camel(name)
    end

    # Back to the tree's shape for export: an annotation with no property
    # set is `true`.
    def finish : Nil
      json[ANNOTATIONS]?.try &.as_h.transform_values! do |value|
        list = value.as_a?
        list ? JSON::Any.new(list.map { |item| finished(item) }) : finished(value)
      end
    end

    private def finished(value : JSON::Any) : JSON::Any
      value.as_h?.try(&.empty?) ? JSON::Any.new(true) : value
    end

    # What `[field ...]` filters: the node a reference names, the child node
    # an attribute holds, or the nearest owner of that kind.
    def related(field : String) : Node?
      id = Names.id(field)
      references[id]?.try { |target| return target }
      child(field).try { |found| return found }

      owner = self.owner
      while current = owner
        return current if current.kind_id == id

        owner = current.owner
      end
    end

    def self_and_descendants : Array(Node)
      [self] + children.flat_map(&.self_and_descendants)
    end

    # Each instance of each annotation, its properties the live object in the
    # tree's `$annotations`: `true` there is read as no properties.
    private def read_annotations : Array(Annotation)
      map = json[ANNOTATIONS]?.try(&.as_h?) || return [] of Annotation
      map.keys.flat_map do |name|
        value = map[name]
        instances = list(value).map { |item| item.as_h? || {} of String => JSON::Any }
        stored = instances.map { |properties| JSON::Any.new(properties) }
        map[name] = value.as_a? ? JSON::Any.new(stored) : stored.first
        instances.map { |properties| Annotation.new(name, Names.id(name), properties) }
      end
    end

    # A multiple annotation's instances; a single one is a list of one.
    private def list(value : JSON::Any?) : Array(JSON::Any)
      return [] of JSON::Any unless value

      value.as_a? || [value]
    end
  end
end
