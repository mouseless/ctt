module Bake::Domain
  # Folds one model's JSON into another's, deeply, by id: the later wins per
  # field, child arrays merge by id the same way, annotations by name (a
  # multiple one appending), and new members are added.
  module Merge
    def self.merge(base : JSON::Any, patch : JSON::Any, metamodel : Metamodel) : Nil
      fold(base.as_h, patch.as_h, metamodel.root, metamodel)
    end

    private def self.fold(base : Hash(String, JSON::Any), patch : Hash(String, JSON::Any), kind : Kind, metamodel : Metamodel) : Nil
      children = kind.children.to_h
      patch.each do |field, value|
        if field == Member::ANNOTATIONS
          base[field] = JSON::Any.new(annotations(base[field]?, value))
        elsif child = children[field]?
          base[field] = JSON::Any.new(members(items(base[field]?), items(value), metamodel.kinds[child], metamodel))
        else
          base[field] = value
        end
      end
    end

    private def self.members(base : Array(JSON::Any), patch : Array(JSON::Any), kind : Kind, metamodel : Metamodel) : Array(JSON::Any)
      patch.each do |item|
        if same = base.find { |existing| id(existing) && id(existing) == id(item) }
          fold(same.as_h, item.as_h, kind, metamodel)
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
      item[Member::NAME]?.try(&.as_s?)
    end
  end
end
