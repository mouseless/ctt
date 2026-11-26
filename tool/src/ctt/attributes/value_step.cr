require "../declarations/attribute_step"

module Ctt::Attributes
  struct ValueStep < Declarations::AttributeStep
    def run(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Nil
      was = node.given_id_key
      give(node, attribute, state)
      state.index.rename(node, was) if node.given_id_key != was
    end

    private def give(node : Trees::Node, attribute : Attribute, state : Transforming::RunState) : Nil
      history, errors = state.history, state.errors
      attribute_key = attribute.key
      single = attribute.collection.single?

      value = if auto
                auto_value(node, attribute, state.requested)
              elsif declaration.value.kind.empty?
                attribute.empty_value(declaration)
              elsif computed?
                computed(node, attribute, state.errors, state.placed_context(self, node)) || return
              else
                self.value.not_nil!
              end
      return unchanged(node, history) unless value

      if (values = value.as_a?) && single
        if values.size > 1
          return errors << TooManyValuesError.new(declaration.value.position, name, values.size, node)
        end

        value = values.first? || JSON::Any.new(nil)
      end

      if function = self.function
        held = node.json[attribute_key]?.try(&.as_a?)
        result = function.apply(held, value.as_a? || [value])
        return unchanged(node, history, value) if result.nil? || result.as_a == held
      end

      adds = declaration.value.kind.entry? || computed?
      given = result || replacing(node, attribute, value, adds)
      same = !single && !result && !value.raw.nil? && !value.as_a?.try(&.empty?)
      return unchanged(node, history, value) if same && node.json[attribute_key]? == given

      state.requested.delete({node, attribute_key}) if value.raw.nil?
      return unchanged(node, history, value) if value.raw.nil? && !node.json.has_key?(attribute_key)

      history.start_attribute(node, name)
      state.earlier.put_if_absent({node, attribute_key}) { node.json[attribute_key]? }
      node.edit_attribute(name, given)
      history.record(node, self, action(value, !single), value.to_json)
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
      first = declaration.value
      unless first.kind.entry?
        result = Functions.evaluate(first, context)
        if failure = result.error || data(result, attribute)
          errors << failure

          return nil
        end

        given = result.value || return JSON::Any.new(nil)
        hash = given.as_h?
        return given if hash.nil? || attribute.collection.hash?

        values = JSON::Any.new(hash.values)
        if mismatch = attribute.mismatch(values, first.position, declaration)
          errors << mismatch

          return nil
        end

        return values
      end

      entries = {} of String => JSON::Any
      declaration.values.each do |entry|
        key = Functions.key(entry.args.first, context)
        result = Functions.evaluate(entry.args.last, context) unless key.is_a?(Error)
        if failure = key.as?(Error) || result.try(&.error)
          errors << failure

          return nil
        end

        held = result.try(&.value) || next
        if mismatch = attribute.mismatch(held, entry.args.last.position, declaration)
          errors << mismatch

          return nil
        end

        entries[key.as(String)] = held
      end

      JSON::Any.new(entries)
    end

    private def adding(node : Trees::Node, attribute_key : String, value : JSON::Any) : JSON::Any
      held = node.json[attribute_key]?.try(&.as_h?) || {} of String => JSON::Any

      JSON::Any.new(held.merge(value.as_h))
    end

    private def unchanged(
      node : Trees::Node, history : Transforming::History,
      value : JSON::Any? = nil,
    ) : Nil
      history.start_attribute(node, name)
      action = value.try(&.raw.nil?) ? Transforming::Action::Remove : action(nil)
      history.record(node, self, action, value.try(&.to_json), unchanged: true)
    end

    private def auto_value(
      node : Trees::Node,
      attribute : Attribute,
      requested : Hash({Trees::Node, String}, Position),
    ) : JSON::Any?
      return nil if node.attribute_value(name)

      attribute.default.try { |default| return JSON.parse(default.to_json) }
      requested[{node, attribute.key}] ||= declaration.position unless attribute.required?

      nil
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

        return TypeMismatchError.new(declaration.value.position, declaration.property, attribute.data_type_names, shown)
      end
      return nil unless declaration.value.kind.call?

      result.value.try { |value| data_value(value, attribute) }
    end

    private def data_value(value : JSON::Any, attribute : Attribute) : Error?
      position = declaration.value.position
      return nil if value.raw.nil?
      if attribute.collection.hash?
        pairs = value.as_h? || return Collections::EntriesExpectedError.new(
          position,
          declaration.property,
          DataType.shown(value),
        )
        pairs.each_value do |held|
          attribute.mismatch(held, position, declaration).try { |error| return error }
        end

        return nil
      end
      return nil if value.as_h?

      attribute.mismatch(value, position, declaration)
    end

    private def computed? : Bool
      value.nil? && !auto
    end
  end
end
