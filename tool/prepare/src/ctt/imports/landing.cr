module Ctt::Imports
  record Landing,
    holder : Hash(String, Trees::Value),
    node_type : Schemas::NodeType?,
    attribute_key : String,
    keyed : Bool do
    def self.in_file(landings : Array(Landing), place : Trees::Place) : Trees::Place
      landings.each { |landing| landing.in_file(place).try { |found| return found } }

      place
    end

    def in_file(place : Trees::Place) : Trees::Place?
      depth = keyed ? 2 : 1
      steps = place.steps
      return nil unless holder.same?(place.holder) && steps.first? == attribute_key
      return nil if place.on_key && steps.size <= depth

      Trees::Place.new(steps: steps.skip(depth), on_key: place.on_key)
    end

    def framing(text : JsonText, content : Trees::Value, schema : Schemas::Schema) : RefFrame::Framing?
      type = node_type || return nil
      attribute = type.attribute(attribute_key) || return nil
      held = schema.held_type(attribute, content)
      if held && (keyed || !attribute.collection.hash?)
        return RefFrame::Framing.new(text, content, content.as_h, held, self)
      end
      return nil if keyed || !(schema.held?(attribute) || attribute.attribute_type.ref?)

      RefFrame::Framing.new(text, content, holder, type, self)
    end
  end
end
