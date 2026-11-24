module Ctt::Transforming
  module Fields
    def self.check(rule : Syntax::Rule, declaration : Syntax::Declaration, selectors : SelectorChecker) : Nil
      block_on_data(rule, declaration, selectors) if declaration.value.kind.block?
      ValueChecker.check_names(declaration)
      edited = selectors.schema.try(&.id?(declaration.property)) || false
      rule.selectors.each do |selector|
        node_type = selectors.named_type_of(selector)
        raise IdEditedError.new(declaration.position, declaration.property) if edited && node_type.nil?

        node_types_given(node_type, declaration, selectors.schema).each do |given, field|
          check_field(given, field, declaration, node_type && given, selectors)
        end
      end
    end

    private def self.block_on_data(
      rule : Syntax::Rule,
      declaration : Syntax::Declaration,
      selectors : SelectorChecker,
    ) : NoReturn
      value = declaration.value
      types = selectors.given_on(rule) { |given| data_types(given, declaration.property) }
      raise Diagnostics::NotSupportedError.new(value.position, value.text) unless types

      raise TypeMismatchError.new(value.position, declaration.property, types, "a node")
    end

    private def self.data_types(node_type : Domain::NodeType, name : String) : Array(String)?
      field = node_type.field(name) || return nil
      return nil if node_type.references.has_key?(field)

      node_type.types[field]?
    end

    private def self.node_types_given(
      node_type : Domain::NodeType?,
      declaration : Syntax::Declaration,
      schema : Domain::Schema?,
    ) : Array({Domain::NodeType, String})
      unless node_type
        node_types = schema.try(&.node_types.values) || [] of Domain::NodeType

        return node_types.compact_map { |any| any.field(declaration.property).try { |field| {any, field} } }
      end

      field = node_type.field(declaration.property) || raise UnknownAttributeError.new(
        declaration.position,
        node_type.keyword,
        declaration.property,
        node_type.attribute_names,
      )

      [{node_type, field}]
    end

    private def self.check_field(
      node_type : Domain::NodeType,
      field : String,
      declaration : Syntax::Declaration,
      named : Domain::NodeType?,
      selectors : SelectorChecker,
    ) : Nil
      value = declaration.value
      edited = selectors.schema.try(&.id?(declaration.property))
      raise IdEditedError.new(declaration.position, declaration.property) if edited

      auto = ValueChecker.auto?(value)
      if null = (ValueChecker.null?(value) ? value : Functions.null_argument(value))
        types = node_type.types[field]? || node_type.items[field]? || [] of String
        raise TypeMismatchError.new(null.position, field, types, ValueChecker::NULL)
      end

      return Refs.check(node_type, field, declaration, auto, selectors) if node_type.references.has_key?(field)

      checking = Functions::Checking.new(named, selectors, declaration.place)
      if Functions.reading?(value)
        Functions.check(value, checking)
        ValueChecker.check_call(declaration, value, node_type, field, selectors)
      elsif value.kind.call?
        function = Functions.checked_list(value) || Functions.unbuilt(value)
        function.check(declaration, node_type.items[field]?, checking)
      end

      if node_type.hash?(field)
        items = node_type.items[field]? || [] of String
        ValueChecker.check_entries(declaration, items, checking) unless auto || declaration.place.try(&.loose)
      elsif !auto
        (node_type.items[field]? || node_type.types[field]?).try { |types| ValueChecker.check(declaration, types) }
      end

      ValueChecker.empty(node_type, field, declaration) if value.kind.empty?
    end

    def self.run(step : Step, node : Domain::Node, state : RunState) : Nil
      trace, errors = state.trace, state.errors
      field = node.node_type.field(step.name) || return
      place = step.declaration.place
      return Entries.run(step, node, field, state) if place && place.entries

      value = if step.auto
                auto(step, node, field, state.requested)
              elsif step.declaration.value.kind.empty?
                ValueChecker.empty(node.node_type, field, step.declaration)
              elsif ValueChecker.computed?(step.declaration)
                computed(step.declaration, node, field, state.errors, state.placed_context(step, node)) || return
              else
                step.value.not_nil!
              end
      return unchanged(step, node, trace) unless value

      if (values = value.as_a?) && !node.node_type.collection?(field)
        if values.size > 1
          return errors << TooManyValuesError.new(step.declaration.value.position, step.name, values.size, node)
        end

        value = values.first? || JSON::Any.new(nil)
      end

      if function = step.function
        held = node.json[field]?.try(&.as_a?)
        result = function.apply(held, value.as_a? || [value])
        return unchanged(step, node, trace, value) if result.nil? || result.as_a == held
      end

      adds = step.declaration.value.kind.entry? || ValueChecker.computed?(step.declaration)
      given = result || replacing(node, field, value, adds)
      same = node.node_type.collection?(field) && !result && !value.raw.nil? && !value.as_a?.try(&.empty?)
      return unchanged(step, node, trace, value) if same && node.json[field]? == given

      state.requested.delete({node, field}) if value.raw.nil?
      return unchanged(step, node, trace, value) if value.raw.nil? && !node.json.has_key?(field)

      trace.start_field(node, step.name)
      state.earlier.put_if_absent({node, field}) { node.json[field]? }
      node.edit_field(step.name, given)
      trace.record(node, step, change(step, value, node.node_type.collection?(field)), value.to_json)
    end

    private def self.replacing(node : Domain::Node, field : String, value : JSON::Any, adds : Bool) : JSON::Any
      return value unless node.node_type.collection?(field) && !value.raw.nil?
      return adding(node, field, value) if adds && value.as_h?
      return value if node.node_type.hash?(field)

      value.as_a? ? value : JSON::Any.new([value])
    end

    private def self.computed(
      declaration : Syntax::Declaration,
      node : Domain::Node,
      field : String,
      errors : Array(Error),
      context : Functions::Context,
    ) : JSON::Any?
      first = declaration.value
      unless first.kind.entry?
        result = Functions.evaluate(first, context)
        if failure = result.error || Takes.data(result, declaration, node, field)
          errors << failure

          return nil
        end

        given = result.value || return JSON::Any.new(nil)
        hash = given.as_h?
        return given if hash.nil? || node.node_type.hash?(field)

        values = JSON::Any.new(hash.values)
        if mismatch = Takes.data_item(values, first.position, declaration, node, field)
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
        if mismatch = Takes.data_item(held, entry.args.last.position, declaration, node, field)
          errors << mismatch

          return nil
        end

        entries[key.as(String)] = held
      end

      JSON::Any.new(entries)
    end

    private def self.adding(node : Domain::Node, field : String, value : JSON::Any) : JSON::Any
      held = node.json[field]?.try(&.as_h?) || {} of String => JSON::Any

      JSON::Any.new(held.merge(value.as_h))
    end

    private def self.unchanged(step : Step, node : Domain::Node, trace : Trace, value : JSON::Any? = nil) : Nil
      trace.start_field(node, step.name)
      change = value.try(&.raw.nil?) ? Change::Remove : change(step, nil)
      trace.record(node, step, change, value.try(&.to_json), unchanged: true)
    end

    private def self.auto(
      step : Step,
      node : Domain::Node,
      field : String,
      requested : Hash({Domain::Node, String}, Position),
    ) : JSON::Any?
      return nil if node.field(step.name)

      node.node_type.defaults[field]?.try { |default| return JSON.parse(default.to_json) }
      requested[{node, field}] ||= step.declaration.position unless node.node_type.required.has_key?(field)

      nil
    end

    private def self.change(step : Step, value : JSON::Any?, list : Bool = false) : Change
      step.function.try { |function| return function.change }
      return Change::Remove if value.try(&.raw.nil?)
      return Change::Edit unless step.action.mark? || step.action.child?
      return Change::Add unless value

      raw = value.raw
      if list
        emptied = raw.nil? || raw.as?(Array).try(&.empty?) || raw.as?(Hash).try(&.empty?)

        return emptied ? Change::Remove : Change::Edit
      end

      case raw
      when true       then Change::Add
      when false, nil then Change::Remove
      else                 Change::Edit
      end
    end
  end
end
