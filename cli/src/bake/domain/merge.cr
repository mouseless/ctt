module Bake::Domain
  # Folds one tree's JSON into another's, deeply, by id: the later wins per
  # field, child arrays merge by id the same way, annotations by name (a
  # multiple one appending), and new nodes are added.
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
        if field == Node::ANNOTATIONS
          base[field] = JSON::Any.new(annotations(base[field]?, value))
        elsif child = children[field]?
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
        if same = base.find { |existing| id(existing) && id(existing) == id(item) }
          fold(same.as_h, item.as_h, kind, schema)
        else
          base << item
        end
      end

      base
    end

    # By name: a list (a multiple annotation) appends, anything else replaces.
    private def self.annotations(base : JSON::Any?, patch : JSON::Any) : Hash(String, JSON::Any)
      merged = base.try(&.as_h?).try(&.dup) || {} of String => JSON::Any
      patch.as_h.each do |name, value|
        existing = merged[name]?.try(&.as_a?)
        merged[name] = existing && value.as_a? ? JSON::Any.new(existing + value.as_a) : value
      end

      merged
    end

    private def self.items(value : JSON::Any?) : Array(JSON::Any)
      value.try(&.as_a?).try(&.dup) || [] of JSON::Any
    end

    private def self.id(item : JSON::Any) : String?
      item[Node::NAME]?.try(&.as_s?)
    end
  end
end
