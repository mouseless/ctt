module Ctt::Extensions
  struct PlacedValuesDeclaration
    def given?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      false
    end

    def run(node : Trees::Node, attribute : Attributes::Attribute, state : Transforming::RunState) : Nil
      items = node.values[attribute.key]?.as?(Trees::Items) || return
      place = slot.not_nil!
      return if items.placed(place).empty?

      context = state.placed_context(self, node)
      given = [] of Trees::Value
      items.substitute do |item|
        held = item.as?(Trees::Entry)
        next nil unless held && held.place == place

        entry = values[held.part]
        filled = held.attachment.try { |attachment| attached(entry, held, attachment, attribute, context, state) }
        filled ||= filled(entry, attribute, context)
        if filled.is_a?(Error)
          state.errors << filled
          next nil
        end

        given.concat(filled)
        filled.map { |value| filled_entry(value, held).as(Trees::Item) }
      end

      state.history.start_attribute(node, name)
      state.history.record(node, self, Transforming::Action::Edit, Trees::Value.new(given))
    end

    private def attached(
      entry : Declarations::Value, held : Trees::Entry, attachment : Trees::Attachment,
      attribute : Attributes::Attribute, context : Functions::Context, state : Transforming::RunState,
    ) : Array(Trees::Value)
      reading = context.copy_with(node: attachment.anchor, entry: attachment.entry, held: attachment.value, place: nil)
      pair = attached_value(entry, held.key || attachment.entry_key, attribute, reading, state)

      pair ? [pair[1]] : [] of Trees::Value
    end

    private def filled(
      entry : Declarations::Value, attribute : Attributes::Attribute, context : Functions::Context,
    ) : Array(Trees::Value) | Error
      given = entry.kind.entry? ? entry.args.last : entry
      result = Functions.listed([given], context)
      result.error.try { |error| return error }
      unless result.nodes.empty?
        return FillOutsideMapError.new(given.position, syntax.property, given.text)
      end

      values = result.value.try(&.as_a?) || [] of Trees::Value
      values.each { |value| attribute.mismatch(value, given.position, syntax, given).try { |error| return error } }

      values
    end

    private def filled_entry(value : Trees::Value, held : Trees::Entry) : Trees::Entry
      entry = Trees::Entry.new(value, held.key)
      entry.attachment = held.attachment

      entry
    end

    private def own_slot?(node : Trees::Node, attribute : Attributes::Attribute) : Bool
      true
    end
  end
end
