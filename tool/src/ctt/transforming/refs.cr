module Ctt::Transforming
  # A ref, single or a list, from both ends: what values it takes, as the
  # compiler checks it, and what a step giving it nodes does to a node, as
  # the program runs.
  module Refs
    # A single ref, as messages name its type.
    TYPE = "ref"

    # Nodes, from a node function's call, `auto`, `none`, and `empty` only
    # as a list; a single one has no empty value. A literal is the wrong
    # type.
    def self.check(
      node_type : Domain::NodeType,
      field : String,
      declaration : Syntax::Declaration,
      auto : Bool,
      selectors : SelectorChecker,
    ) : Nil
      value = declaration.value
      if value.kind.empty? && !node_type.items.has_key?(field)
        raise NoEmptyValueError.new(value.position, declaration.property, TYPE)
      end
      return if auto || value.kind.null? || value.kind.empty?

      pointed = Domain::Naming.kebab(node_type.references[field])
      if function = Functions::LISTS[value.text]?
        return function.check(declaration, node_type.items.has_key?(field) ? [pointed] : nil, selectors, nodes: true)
      end
      return Functions.check_nodes(value, selectors) if value.kind.call?

      given = Domain::Naming.article(ValueChecker::LITERALS[value.kind]? || value.kind.to_s.downcase)
      raise TypeMismatchError.new(value.position, declaration.property, [pointed], given)
    end

    # The nodes a call gives from the node: a single ref takes one, of its
    # node type, and a list joins them to its own, each kept once.
    def self.run(step : Step, node : Domain::Node, trace : Trace, errors : Array(Error)) : Nil
      field = node.node_type.field(step.name) || return
      node_type = Domain::Naming.kebab(node.node_type.references[field])
      value = step.declaration.value
      return exclude(step, node, field, trace) if Functions::LISTS.has_key?(value.text)

      targets = Functions.nodes(value, node, step.rule.ampersand(node))
      list = node.node_type.items.has_key?(field)
      return errors << TooManyNodesError.new(value.position, step.name, node_type, targets) if !list && targets.size > 1

      if wrong = targets.find { |target| target.node_type.keyword != node_type }
        return errors << WrongNodeTypeError.new(value.position, step.name, node_type, wrong)
      end

      if twin = targets.find { |target| !target.twins.empty? }
        count = twin.twins.size + 1
        return errors << Domain::AmbiguousRefError.new(
          value.position,
          twin.ref_id,
          count,
          twin.node_type.keyword,
          step.name,
        )
      end

      targets = node.referenced(field) | targets if list
      ids = targets.map { |target| JSON::Any.new(target.ref_id) }
      given = list ? JSON::Any.new(ids) : (ids.first? || JSON::Any.new(nil))
      trace.start_field(node, step.name)
      return trace.record(node, step, Trace::EDITED, given.to_json, unchanged: true) if node.json[field]? == given

      node.edit_field(step.name, given)
      node.link(field, targets)
      trace.record(node, step, Trace::EDITED, given.to_json)
    end

    # `exclude(select(...))` on a list of refs: the refs to the nodes it's
    # given out of the list, the nodes staying where they are.
    private def self.exclude(step : Step, node : Domain::Node, field : String, trace : Trace) : Nil
      held = node.referenced(field)
      kept = held - Functions::Exclude.new.nodes(step.declaration.value, node, step.rule.ampersand(node))
      trace.start_field(node, step.name)
      return trace.record(node, step, Output::Explainer::REMOVED, unchanged: true) if kept.size == held.size

      node.edit_field(step.name, JSON::Any.new(kept.map { |target| JSON::Any.new(target.ref_id) }))
      node.link(field, kept)
      trace.record(node, step, Output::Explainer::REMOVED)
    end
  end
end
