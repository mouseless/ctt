module Ctt::Attributes
  struct ValueDeclaration
    def run(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Nil
      was = node.given_id_key
      give(node, attribute, state)
      state.tree.renamed(node, was) if node.given_id_key != was
    end

    private def give(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Nil
      if listing_attached?(node, attribute, state)
        state.requests.unfill(node, attribute.key, 1..(node.attachments(attribute.key).try(&.size) || 0))

        return state.errors << attached_list(attribute)
      end

      attached(node, attribute, state).try { |attachments| return fill(node, attribute, attachments, state) }
      reordering = function.as?(Functions::ReorderingFunction)
      return reorder(node, attribute, reordering, state) if reordering

      history, errors = state.history, state.errors
      attribute_key = attribute.key
      single = attribute.collection.single?

      value = compiled.given_by(self, node, attribute, state) || return

      if (values = value.as_a?) && single
        if values.size > 1
          return errors << TooManyValuesError.new(syntax.value.position, name, values.size, node)
        end

        value = values.first? || JSON::Any.new(nil)
      end

      if function = self.function
        held = node.json[attribute_key]?.try(&.as_a?)
        result = function.apply(held, value.as_a? || [value])
        return unchanged(node, history, value) if result.nil? || result.as_a == held
      end

      adds = syntax.value.kind.entry? || computed?
      given = result || replacing(node, attribute, value, adds)
      same = !single && !result && !value.raw.nil? && !value.as_a?.try(&.empty?)
      return unchanged(node, history, value) if same && node.json[attribute_key]? == given

      state.requests.withdraw(node, attribute_key) if value.raw.nil?
      return unchanged(node, history, value) if value.raw.nil? && !node.json.has_key?(attribute_key)

      history.start_attribute(node, name)
      state.earlier.keep(node, attribute_key) { node.json[attribute_key]? }
      node.edit_attribute(name, given)
      history.record(node, self, action(value, !single), value)
    end

    private def reorder(
      node : Trees::Node,
      attribute : Attribute,
      reordering : Functions::ReorderingFunction,
      state : Transforming::RunState,
    ) : Nil
      history = state.history
      held = node.json[attribute.key]?
      return unchanged(node, history) if held.nil? || held.raw.nil?

      given = reordering.values_or_entries(held, compiled, state.context(self, node))
      return state.errors << given if given.is_a?(Error)
      return unchanged(node, history, given) if given.to_json == held.to_json

      history.start_attribute(node, name)
      state.earlier.keep(node, attribute.key) { held }
      node.edit_attribute(name, given)
      history.record(node, self, Transforming::Action::Edit, given)
    end

    private def attached_list(attribute : Attribute) : AttachedListError
      AttachedListError.new(syntax.value.position, name, attribute.collection.hash? ? "hash" : "list")
    end

    private def listing_attached?(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Bool
      return false unless state.read_root && attribute.holds_values?
      return false if node.attachments(attribute.key).try(&.empty?) != false

      !function.nil? || syntax.values.size > 1
    end

    private def attached(
      node : Trees::Node,
      attribute : Attribute,
      state : Transforming::RunState,
    ) : Array(Trees::Attachment)?
      return nil unless state.read_root && attribute.holds_values? && function.nil?

      value = compiled
      return nil if value.auto?
      return nil if (value.kind.empty? || value.kind.null?) && syntax.place.try(&.kept).nil?

      attachments = node.attachments(attribute.key) || return nil
      attachments unless attachments.empty?
    end

    private def fill(
      node : Trees::Node,
      attribute : Attribute,
      attachments : Array(Trees::Attachment),
      state : Transforming::RunState,
    ) : Nil
      context = state.context(self, node)
      place = syntax.place
      fills = node.fills(attribute.key)
      attachments.each_with_index do |attachment, index|
        next unless place.nil? || place.keeps?(attachment)

        key = attachment.held_key || attachment.anchor.id.text
        next fills.delete(attachment) if compiled.kind.null?
        if compiled.kind.empty?
          empty = attribute.data_type.try(&.empty) || return state.errors << no_empty(attribute)
          next fills[attachment] = {key, empty}
        end

        reading = context.copy_with(node: attachment.anchor, entry: attachment.entry, held: attachment.value, place: nil)
        pair = attached_value(key, attribute, reading, state)
        next fills[attachment] = pair if pair

        return state.requests.unfill(node, attribute.key, (index + 1)..(index + 1))
      end
      state.requests.fill_again(node, attribute.key)
      filled = [] of {String, JSON::Any}
      attachments.each_with_index(1) do |attachment, place|
        pair = fills[attachment]?
        next filled << pair if pair

        state.requests.unfill(node, attribute.key, place..place)
      end
      values = filled.map(&.[1])
      given = attribute.collection.hash? ? JSON::Any.new(filled.to_h) : JSON::Any.new(values)
      state.history.start_attribute(node, name)
      node.edit_attribute(name, given)
      state.history.record(node, self, Transforming::Action::Edit, given)
    end

    private def no_empty(attribute : Attribute) : NoEmptyValueError
      NoEmptyValueError.new(syntax.value.position, syntax.property, attribute.data_type.try(&.name) || "")
    end

    private def attached_value(
      key : String,
      attribute : Attribute,
      context : Functions::Context,
      state : Transforming::RunState,
    ) : {String, JSON::Any}?
      value = compiled
      result = value.evaluate(context)
      if failure = result.error
        state.errors << failure

        return nil
      end

      given = result.value
      if result.entry.nil? && given.try { |held| held.as_a? || held.as_h? }
        state.errors << attached_list(attribute)

        return nil
      end

      if attribute.collection.hash? && result.entry.nil? && given
        state.errors << Collections::EntriesExpectedError.new(value.position, name, Attributes::DataType.shown(given))

        return nil
      end

      pair = result.entry || {key, given || return nil}
      if mismatch = attribute.mismatch(pair[1], value.position, syntax)
        state.errors << mismatch

        return nil
      end

      pair
    end

    private def replacing(node : Trees::Node, attribute : Attribute, value : JSON::Any, adds : Bool) : JSON::Any
      return value if attribute.collection.single? || value.raw.nil?
      return adding(node, attribute.key, value) if adds && value.as_h?
      return value if attribute.collection.hash?

      value.as_a? ? value : JSON::Any.new([value])
    end

    private def computed(
      node : Trees::Node,
      attribute : Attribute,
      errors : Array(Error),
      context : Functions::Context,
    ) : JSON::Any?
      first = compiled
      unless first.kind.entry?
        result = listed? ? Functions.listed(values, context) : first.evaluate(context)
        if failure = result.error || data(result, attribute)
          errors << failure

          return nil
        end

        given = result.value || return JSON::Any.new(nil)
        hash = given.as_h?
        return given if hash.nil? || attribute.collection.hash?
        return JSON::Any.new(nil) if hash.empty? && attribute.collection.single?

        if attribute.collection.single? && result.entry.nil?
          errors << TypeMismatchError.new(
            first.position, syntax.property, attribute.data_type_names, Schemas::Schema::TYPE_HASH.naming.article,
          )

          return nil
        end

        values = JSON::Any.new(hash.values)
        if mismatch = attribute.mismatch(values, first.position, syntax)
          errors << mismatch

          return nil
        end

        return values
      end

      entries = {} of String => JSON::Any
      self.values.each do |entry|
        result = entry.evaluate(context)
        if failure = result.error
          errors << failure

          return nil
        end

        key, held = result.entry || next
        if mismatch = attribute.mismatch(held, entry.args.last.position, syntax)
          errors << mismatch

          return nil
        end

        entries[key] = held
      end

      JSON::Any.new(entries)
    end

    private def adding(node : Trees::Node, attribute_key : String, value : JSON::Any) : JSON::Any
      held = node.json[attribute_key]?.try(&.as_h?) || {} of String => JSON::Any
      return JSON::Any.new(value.as_h.merge(held)) if default?

      JSON::Any.new(held.merge(value.as_h))
    end

    def given?(node : Trees::Node, attribute : Attribute) : Bool
      !attribute.collection.hash? && super
    end

    private def unchanged(
      node : Trees::Node, history : Transforming::History,
      value : JSON::Any? = nil,
    ) : Nil
      history.start_attribute(node, name)
      action = value.try(&.raw.nil?) ? Transforming::Action::Remove : action(nil)
      history.record(node, self, action, value, unchanged: true)
    end

    def auto_value(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : JSON::Any?
      unless node.attribute_value(name)
        attribute.default.try { |default| return JSON.parse(default.to_json) }
        state.requests.ask(node, attribute.key, syntax.position) unless attribute.required?
      end

      unchanged(node, state.history)
    end

    def removal(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : JSON::Any?
      attribute_key = attribute.key
      removed = JSON::Any.new(nil)
      state.requests.withdraw(node, attribute_key)
      return unchanged(node, state.history, removed) unless node.json.has_key?(attribute_key)

      state.history.start_attribute(node, name)
      state.earlier.keep(node, attribute_key) { node.json[attribute_key]? }
      node.edit_attribute(name, removed)
      state.history.record(node, self, Transforming::Action::Remove, removed)
    end

    def empty_value(attribute : Attribute) : JSON::Any?
      attribute.empty_value(syntax)
    end

    def written(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : JSON::Any?
      return value.not_nil! unless computed?

      computed(node, attribute, state.errors, state.placed_context(self, node))
    end

    private def action(
      value : JSON::Any?,
      list : Bool = false,
    ) : Transforming::Action
      self.function.try { |function| return function.action }
      return Transforming::Action::Remove if value.try(&.raw.nil?)
      return Transforming::Action::Edit unless attribute_type.try(&.mark?)
      return Transforming::Action::Add unless value

      raw = value.raw
      if list
        emptied = raw.nil? || raw.as?(Array).try(&.empty?) || raw.as?(Hash).try(&.empty?)

        return emptied ? Transforming::Action::Remove : Transforming::Action::Edit
      end

      case raw
      when true       then Transforming::Action::Add
      when false, nil then Transforming::Action::Remove
      else                 Transforming::Action::Edit
      end
    end

    private def data(result : Functions::Result, attribute : Attribute) : Error?
      if found = result.nodes.first?
        shown = found.node_type.keyword.naming.article

        return TypeMismatchError.new(syntax.value.position, syntax.property, attribute.data_type_names, shown)
      end
      return nil unless syntax.value.kind.call? || listed?

      result.value.try { |value| data_value(value, attribute) }
    end

    private def data_value(value : JSON::Any, attribute : Attribute) : Error?
      position = syntax.value.position
      return nil if value.raw.nil?
      if attribute.collection.hash?
        pairs = value.as_h? || return Collections::EntriesExpectedError.new(
          position,
          syntax.property,
          DataType.shown(value),
        )
        pairs.each_value do |held|
          attribute.mismatch(held, position, syntax).try { |error| return error }
        end

        return nil
      end
      return nil if value.as_h?

      attribute.mismatch(value, position, syntax)
    end

    private def computed? : Bool
      value.nil? && !auto
    end

    private def listed? : Bool
      values.size > 1
    end
  end
end
