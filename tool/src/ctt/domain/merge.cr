module Ctt::Domain
  # Folds one tree's JSON into another's, deeply, by ID: the later wins per
  # field, a `null` missing, child arrays merge by ID the same way, and new
  # nodes, or nodes of a node type declaring no ID, are added.
  module Merge
    def self.merge(base : JSON::Any, patch : JSON::Any, schema : Schema) : Nil
      fold(base.as_h, patch.as_h, schema.root, schema)
    end

    private def self.fold(
      base : Hash(String, JSON::Any),
      patch : Hash(String, JSON::Any),
      node_type : NodeType,
      schema : Schema,
    ) : Nil
      children = node_type.children.to_h
      patch.each do |field, value|
        next if value.raw.nil?

        if node_type.hash?(field)
          base[field] = hashes(base[field]?, value, children[field]?.try { |child| schema.node_types[child] }, schema)
        elsif child = children[field]?
          base[field] = JSON::Any.new(nodes(items(base[field]?), items(value), schema.node_types[child], schema))
        else
          base[field] = value
        end
      end
    end

    private def self.nodes(
      base : Array(JSON::Any),
      patch : Array(JSON::Any),
      node_type : NodeType,
      schema : Schema,
    ) : Array(JSON::Any)
      patch.each do |item|
        own = id(item, node_type)
        if own && (same = base.find { |existing| id(existing, node_type) == own })
          fold(same.as_h, item.as_h, node_type, schema)
        else
          base << item
        end
      end

      base
    end

    # A hash merges key by key, the later winning per key; a hash of child
    # nodes folds each node in, as a list's items by ID, and with no ID adds
    # each, as a list does: loading reads it as the list it is.
    private def self.hashes(
      base : JSON::Any?,
      patch : JSON::Any,
      node_type : NodeType?,
      schema : Schema,
    ) : JSON::Any
      if node_type && !node_type.id_field
        return JSON::Any.new(entries(base) + entries(patch))
      end

      merged = base.try(&.as_h?).try(&.dup) || {} of String => JSON::Any
      patch.as_h?.try &.each do |key, entry|
        held = merged[key]?.try(&.as_h?)
        incoming = entry.as_h?
        if node_type && held && incoming
          fold(held, incoming, node_type, schema)
        else
          merged[key] = entry
        end
      end

      JSON::Any.new(merged)
    end

    private def self.entries(value : JSON::Any?) : Array(JSON::Any)
      value.try { |held| held.as_a? || held.as_h?.try(&.values) } || [] of JSON::Any
    end

    private def self.items(value : JSON::Any?) : Array(JSON::Any)
      value.try(&.as_a?).try(&.dup) || [] of JSON::Any
    end

    # On a node type not declaring it, an `id` is no ID.
    private def self.id(item : JSON::Any, node_type : NodeType) : String?
      item.as_h?.try { |object| node_type.given_id(object) }
    end
  end
end
