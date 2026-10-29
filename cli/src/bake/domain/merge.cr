module Bake::Domain
  # Folds one model's JSON into another's, deeply, by id: the later wins per
  # field, child arrays merge by id the same way, annotations append, and new
  # members are added.
  module Merge
    def self.merge(base : JSON::Any, patch : JSON::Any, metamodel : Metamodel) : Nil
      fold(base.as_h, patch.as_h, metamodel.root, metamodel)
    end

    private def self.fold(base : Hash(String, JSON::Any), patch : Hash(String, JSON::Any), kind : Kind, metamodel : Metamodel) : Nil
      children = kind.children.to_h
      patch.each do |field, value|
        if field == Member::ANNOTATIONS
          base[field] = JSON::Any.new(items(base[field]?) + items(value))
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

    private def self.items(value : JSON::Any?) : Array(JSON::Any)
      value.try(&.as_a?).try(&.dup) || [] of JSON::Any
    end

    private def self.id(item : JSON::Any) : String?
      item[Member::NAME]?.try(&.as_s?)
    end
  end
end
