module Bake::Domain
  # Folds one tree's JSON into another's, deeply, by ID: the later wins per
  # field, child arrays merge by ID the same way, and new nodes, or nodes of a
  # kind declaring no ID, are added.
  module Merge
    def self.merge(base : JSON::Any, patch : JSON::Any, schema : Schema) : Nil
      fold(base.as_h, patch.as_h, schema.root, schema)
    end

    private def self.fold(
      base : Hash(String, JSON::Any),
      patch : Hash(String, JSON::Any),
      kind : Kind,
      schema : Schema,
    ) : Nil
      children = kind.children.to_h
      patch.each do |field, value|
        if child = children[field]?
          base[field] = JSON::Any.new(nodes(items(base[field]?), items(value), schema.kinds[child], schema))
        else
          base[field] = value
        end
      end
    end

    private def self.nodes(
      base : Array(JSON::Any),
      patch : Array(JSON::Any),
      kind : Kind,
      schema : Schema,
    ) : Array(JSON::Any)
      patch.each do |item|
        own = id(item, kind)
        if own && (same = base.find { |existing| id(existing, kind) == own })
          fold(same.as_h, item.as_h, kind, schema)
        else
          base << item
        end
      end

      base
    end

    private def self.items(value : JSON::Any?) : Array(JSON::Any)
      value.try(&.as_a?).try(&.dup) || [] of JSON::Any
    end

    # An item's given ID; on a kind not declaring it, an `id` is no ID.
    private def self.id(item : JSON::Any, kind : Kind) : String?
      return unless kind.fields.includes?(Node::ID_ATTRIBUTE)

      item[Node::ID_ATTRIBUTE]?.try(&.as_s?)
    end
  end
end
