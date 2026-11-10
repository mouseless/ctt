module Bake::Domain
  # A node of a kind, wrapping its own JSON object: edits change the JSON,
  # which is what the tree exports. A child node in a single attribute,
  # `attribute`, has no ID: it's known by its owner and that attribute.
  class Node
    NAME = "id"

    getter kind : Kind
    getter json : Hash(String, JSON::Any)
    getter owner : Node?
    # The owner's key holding this node, for one in a single attribute.
    getter attribute : String?
    getter children = [] of Node
    getter name_id : Int32
    getter kind_id : Int32
    # The node's place in the tree, so candidates keep the tree's order.
    property index = 0
    # Nodes this one's `x-ref` fields name, by the field's name id.
    getter references = {} of Int32 => Node
    # False once a rule renews or clears it: its owner no longer holds it.
    property? attached = true

    def initialize(@kind : Kind, @json : Hash(String, JSON::Any), @owner : Node? = nil, @attribute : String? = nil)
      @name_id = Names.id(name)
      @kind_id = Names.id(kind.keyword)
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
  end
end
