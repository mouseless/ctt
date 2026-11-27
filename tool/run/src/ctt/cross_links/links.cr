module Ctt::CrossLinks
  class Links
    def unreference : Nil
      referrers.each do |id, referring|
        referring.each do |referrer|
          attribute = referrer.node_type.attributes.each_value.find do |held|
            held.attribute_type.ref? && held.key.naming.id == id
          end
          attribute_key = attribute.try(&.key) || next
          kept = referrer.links.references[id] - [@node]
          referrer.links.references[id] = kept
          ids = Links.ref_ids(kept)
          if attribute.try { |found| !found.collection.single? }
            referrer.json[attribute_key] = JSON::Any.new(ids)
          else
            referrer.json.delete(attribute_key)
          end
        end
      end

      referrers.clear
    end

    def write_referenced_ids : Nil
      return if @node.removed?

      write_ref_ids
      references.each_value do |targets|
        targets.each do |target|
          next unless target.id.generated? && !target.removed?

          target.json[target.node_type.id_key] = JSON::Any.new(target.id.text)
        end
      end
    end

    private def write_ref_ids : Nil
      @node.node_type.attributes.each_value do |attribute|
        next unless attribute.attribute_type.ref?

        attribute_key = attribute.key
        targets = references[attribute_key.naming.id]? || next
        next unless @node.json.has_key?(attribute_key)

        ids = Links.ref_ids(targets.reject(&.removed?))
        @node.json[attribute_key] = attribute.collection.single? ? ids.first? || next : JSON::Any.new(ids)
      end
    end

    def referenced(name : String) : Array(Trees::Node)
      references[name.naming.id]? || [] of Trees::Node
    end

    def referring(name : String) : Array(Trees::Node)
      referrers[name.naming.id]? || [] of Trees::Node
    end
  end
end
