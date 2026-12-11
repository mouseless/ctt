module Ctt::Attributes
  struct ValueDeclaration
    def run(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Nil
      was = node.given_id_key
      give(node, attribute, state)
      state.tree.renamed(node, was) if node.given_id_key != was
    end

    private def give(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Nil
      if attribute.attaches_values? && (attachments = given_attachments(node, attribute.key, state))
        return state.errors << attached_list(attribute) unless function.nil? && values.size == 1
        return fill_asked(node, attribute, attachments, state) if compiled.auto?
        return fill(node, attribute, attachments, state) unless clears?
      end
      return unchanged(node, state.history) if mapped_empty?(node, attribute, state)

      part = syntax.place.try(&.kept)
      return positioned(node, attribute, part, state) if part && attribute.holds_value_list?

      reordering = function.as?(Functions::ReorderingFunction)
      return reorder(node, attribute, reordering, state) if reordering
      if (removal = function.as?(Functions::Remove)) && attribute.collection.hash?
        return edit_list(node, attribute, removal, [] of Trees::Value, nil, state)
      end

      history, errors = state.history, state.errors
      attribute_key = attribute.key
      single = attribute.collection.single?

      value = compiled.given_by(self, node, attribute, state) || return

      if (values = value.as_a?) && single
        if values.size > 1
          return errors << TooManyValuesError.new(syntax.value.position, name, values.size, node)
        end

        value = values.first? || Trees::NONE
      end

      self.function.try { |function| return edit_list(node, attribute, function, value.as_a? || [value], value, state) }

      adds = syntax.value.kind.entry? || computed?
      given = replacing(node, attribute, value, adds)
      built = node[attribute_key]?
      return if slot && built == given

      value = configured(built, given) if slot && !single
      same = !single && !value.none? && !value.as_a?.try(&.empty?)
      return unchanged(node, history, value) if same && node[attribute_key]? == given

      state.requests.withdraw(node, attribute_key) if value.none?
      return unchanged(node, history, value) if value.none? && !node.values.has_key?(attribute_key)

      edit(node, attribute_key, given, action(value, !single), value, state)
    end

    private def edit_list(
      node : Trees::Node, attribute : Attribute, function : Functions::ListFunction, values : Array(Trees::Value),
      shown : Trees::Value?,
      state : Transforming::RunState,
    ) : Nil
      held = node.values[attribute.key]?.as?(Trees::Items)
      copied = held.try { |items| Trees::Items.new(items.all.dup) }
      edited = function.edit(copied, values, compiled, state.context(self, node))
      return state.errors << edited if edited.is_a?(Error)

      given = edited.try(&.value(attribute.collection.hash?))
      return unchanged(node, state.history, shown) if given.nil? || given == node[attribute.key]?

      edit(node, attribute.key, given, function.action, shown || given, state)
    end

    private def edit(
      node : Trees::Node, attribute_key : String, given : Trees::Value,
      action : Transforming::Action, shown : Trees::Value,
      state : Transforming::RunState,
      held : Trees::Value? = node[attribute_key]?,
    ) : Nil
      state.history.start_attribute(node, name)
      state.earlier.keep(node, attribute_key) { held }
      relation = node.node_type.attribute(attribute_key).try do |held|
        CrossLinks::RelationWrite.new(node, held, self, state) if held.relation
      end
      node.edit_attribute(name, given)
      state.history.record(node, self, action, shown)
      relation.try(&.execute)
    end

    private def configured(built : Trees::Value?, given : Trees::Value) : Trees::Value
      marks = built.try(&.as_a?).try(&.tally) || {} of Trees::Value => Int32
      added = given.as_a.reject do |each|
        left = marks[each]? || 0
        marks[each] = left - 1 if left > 0

        left > 0
      end

      Trees::Value.new(added)
    end

    private def failed(errors : Array(Error), error : Error) : Nil
      errors << error

      nil
    end

    private def replacing(node : Trees::Node, attribute : Attribute, value : Trees::Value, adds : Bool) : Trees::Value
      return value if attribute.collection.single? || value.none?
      return adding(node, attribute.key, value) if adds && value.as_h?
      return value if attribute.collection.hash?

      value.as_a? ? value : Trees::Value.new([value])
    end

    private def computed(
      node : Trees::Node,
      attribute : Attribute,
      errors : Array(Error),
      context : Functions::Context,
    ) : Trees::Value?
      first = compiled
      return entries(attribute, errors, context) if first.kind.entry?

      result = listed? ? listed(attribute, context) : first.evaluate(context)
      (result.error || data(result, attribute)).try { |failure| return failed(errors, failure) }

      given = result.value || return Trees::NONE
      hash = given.as_h?
      return given if hash.nil? || attribute.collection.hash?
      return Trees::NONE if hash.empty? && attribute.collection.single?

      if attribute.collection.single? && result.entry.nil?
        shown = Schemas::Schema::TYPE_HASH.naming.article
        return failed(errors, TypeMismatchError.new(first.position, syntax.property, attribute.data_types, shown))
      end

      values = Trees::Value.new(hash.values)
      attribute.mismatch(values, first.position, syntax, first).try { |mismatch| return failed(errors, mismatch) }

      values
    end

    private def entries(attribute : Attribute, errors : Array(Error), context : Functions::Context) : Trees::Value?
      entries = {} of String => Trees::Value
      values.each do |entry|
        result = entry.evaluate(context)
        result.error.try { |failure| return failed(errors, failure) }

        key, held = result.entry || next
        unless held.none?
          attribute.mismatch(held, entry.args.last.position, syntax).try { |mismatch| return failed(errors, mismatch) }
        end

        entries[key] = held
      end

      Trees::Value.new(entries)
    end

    private def adding(node : Trees::Node, attribute_key : String, value : Trees::Value) : Trees::Value
      held = node[attribute_key]?.try(&.as_h?) || {} of String => Trees::Value
      merged = default? ? value.as_h.merge(held) : held.merge(value.as_h)

      Trees::Value.new(merged.reject { |_, given| given.none? })
    end

    def given?(node : Trees::Node, attribute : Attribute) : Bool
      !attribute.collection.hash? && node.attachments(attribute.key).try(&.empty?) != false && super
    end

    private def unchanged(
      node : Trees::Node, history : Transforming::History,
      value : Trees::Value? = nil,
    ) : Nil
      history.start_attribute(node, name)
      action = value.try(&.none?) ? Transforming::Action::Remove : action(nil)
      history.record(node, self, action, value, unchanged: true)
    end

    def auto_value(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Trees::Value?
      unless node.attribute_value(name)
        attribute.default.try { |default| return default.clone }
        state.requests.ask(node, attribute.key, syntax.position) unless attribute.required?
      end

      unchanged(node, state.history)
    end

    def removal(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Trees::Value?
      return clear_held(node, attribute, false, state) if attribute.holds_value_collection?

      attribute_key = attribute.key
      state.requests.withdraw(node, attribute_key)
      state.requests.fill_again(node, attribute_key)
      return unchanged(node, state.history, Trees::NONE) unless node.values.has_key?(attribute_key)

      edit(node, attribute_key, Trees::NONE, Transforming::Action::Remove, Trees::NONE, state)
    end

    def empty_value(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Trees::Value?
      return clear_held(node, attribute, true, state) if attribute.holds_value_collection?

      attribute.empty_value(syntax)
    end

    def written(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Trees::Value?
      return spelled(attribute) || value.not_nil! unless computed?

      computed(node, attribute, state.errors, state.placed_context(self, node))
    end

    private def spelled(attribute : Attribute) : Trees::Value?
      listing = attribute.enum_type || return nil
      first = syntax.value
      given = first.kind.call? ? Functions.added(first) : syntax.values

      Syntax::Value.combined(given.map { |each| listing.spelled(each) })
    end

    private def action(
      value : Trees::Value?,
      list : Bool = false,
    ) : Transforming::Action
      self.function.try { |function| return function.action }
      return Transforming::Action::Remove if value.try(&.none?)
      return Transforming::Action::Edit unless attribute_type.try(&.mark?)
      return Transforming::Action::Add unless value

      if list
        emptied = value.none? || value.as_a?.try(&.empty?) || value.as_h?.try(&.empty?)

        return emptied ? Transforming::Action::Remove : Transforming::Action::Edit
      end

      case value.raw
      when true               then Transforming::Action::Add
      when false, Trees::None then Transforming::Action::Remove
      else                         Transforming::Action::Edit
      end
    end

    private def data(result : Functions::Result, attribute : Attribute) : Error?
      if found = result.nodes.first?
        if attribute.holds_nodes?
          return Extensions::FillOutsideMapError.new(syntax.value.position, syntax.property, compiled.text)
        end

        shown = found.node_type.keyword.naming.article

        return TypeMismatchError.new(syntax.value.position, syntax.property, attribute.data_types, shown)
      end
      return nil if listed? || !syntax.value.kind.call?

      result.value.try do |value|
        data_value(value, attribute, syntax.value.position, compiled, result.text, result.named)
      end
    end

    private def listed(attribute : Attribute, context : Functions::Context) : Functions::Result
      Functions.listed(values, context) { |argument, given| data_value(given, attribute, argument.position, argument) }
    end

    private def data_value(
      value : Trees::Value,
      attribute : Attribute,
      position : Position,
      read : Declarations::Value,
      text : Bool = false,
      named : Bool = false,
    ) : Error?
      return nil if value.none?
      if attribute.collection.hash?
        shown = DataType.shown(value)
        pairs = value.as_h? || return Collections::EntriesExpectedError.new(position, syntax.property, shown)
        pairs.each_value { |held| attribute.mismatch(held, position, syntax).try { |error| return error } }

        return nil
      end
      return nil if value.as_h?

      attribute.mismatch(value, position, syntax, read, text, named)
    end

    private def computed? : Bool
      value.nil? && !auto
    end

    private def listed? : Bool
      values.size > 1
    end
  end
end
