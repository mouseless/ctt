module Ctt::Transforming
  class RunChecks
    getter warnings : Array(Diagnostics::Diagnostic)

    def initialize(
      @trees : Trees::TreeContainer,
      @requests : Requests,
      @errors : Array(Error),
      @misses : Array(Error),
      @warnings : Array(Diagnostics::Diagnostic),
      @stopped : Bool = false,
    )
    end

    def check : Nil
      return Errors.fail(in_order(@errors), @warnings) if @stopped

      Errors.fail(in_order(@errors + @misses + nothing_built + required), @warnings)
    end

    def check_rules : Nil
      Errors.fail(in_order(@errors))
    end

    private def nothing_built : Array(Error)
      errors = [] of Error
      @requests.each_nothing_built do |at, attribute, selectors|
        errors << Extensions::NothingBuiltError.new(at, attribute, selectors)
      end

      errors
    end

    private def required : Array(Error)
      errors = [] of Error
      Trees::TreeName.all.each { |name| required_in(name.tree(@trees), errors) }
      @requests.each_mapped do |node, attribute_key, at|
        next if node.removed? || node.has_attribute?(attribute_key)
        next unless (node.attachments(attribute_key) || [] of Trees::Attachment).empty?

        name = attribute_key.naming.kebab
        errors << Attributes::RequiredMissingError.new(at, node, name, by_rule: true, mapped: true)
      end
      @requests.each_unfilled do |node, attribute_key, place, at|
        name = attribute_key.naming.kebab
        attribute = node.node_type.attribute(attribute_key)
        unbuilt = attribute.try { |held| held.union.try(&.kind.unbuilt(at, node, held, place)) }
        unbuilt ||= Attributes::RequiredMissingError.new(at, node, name, by_rule: true, place: place, mapped: false)
        errors << unbuilt
      end
      @requests.each do |node, attribute_key, at|
        next if node.removed?
        next if node.has_attribute?(attribute_key)

        attribute = node.node_type.attribute(attribute_key) || next

        errors << node.tree_name.missing(at, node, attribute, by_rule: true)
      end

      errors
    end

    private def required_in(tree : Trees::Tree, errors : Array(Error)) : Nil
      tree.root_node.try do |root|
        missing(errors, tree.schema.root, root) do |key|
          root.has_attribute?(key)
        end
      end
      tree.nodes.each do |node|
        next if node.removed? || node.halted?

        missing(errors, node.node_type, node) { |key| node.has_attribute?(key) }
      end
    end

    private def in_order(errors : Array(Error)) : Array(Error)
      files = {} of String => Int32
      errors.each_with_index.to_a.sort_by! do |error, index|
        at = error.diagnostic
        {at.line ? 1 : 0, files[at.file] ||= files.size, at.line || 0, at.column || 0, index}
      end.map(&.[0])
    end

    private def missing(
      errors : Array(Error),
      node_type : Schemas::NodeType,
      node : Trees::Node,
      & : String -> Bool
    ) : Nil
      node_type.attributes.each_value do |attribute|
        at = attribute.required || next
        key = attribute.key
        next if key == node_type.id_attribute_key || yield key

        errors << node.tree_name.missing(at, node, attribute, by_rule: false)
      end
    end
  end
end
