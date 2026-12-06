module Ctt::CrossLinks
  class Links
    def unreference : Nil
      referrers.each do |id, referring|
        referring.each do |referrer|
          attribute = referrer.node_type.attributes.each_value.find do |held|
            held.attribute_type.ref? && held.key.naming.id == id
          end
          attribute_key = attribute.try(&.key) || next
          kept = referrer.refs(attribute_key) - [@node]
          if attribute.try(&.collection.single?)
            referrer.values.delete(attribute_key)
          else
            referrer.values[attribute_key] = Trees::Refs.new(kept)
          end
        end
      end

      referrers.clear
    end

    def referring(name : String) : Array(Trees::Node)
      referrers[name.naming.id]? || [] of Trees::Node
    end
  end
end
