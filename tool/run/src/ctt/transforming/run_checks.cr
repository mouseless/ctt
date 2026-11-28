module Ctt::Transforming
  class RunChecks
    getter warnings : Array(Diagnostics::Diagnostic)

    def initialize(
      @trees : Trees::TreeContainer,
      @requests : Requests,
      @errors : Array(Error),
      @misses : Array(Error),
      @warnings : Array(Diagnostics::Diagnostic),
    )
    end

    def check : Nil
      Errors.fail(in_order(@errors + @misses + required), @warnings)
    end

    def check_rules : Nil
      Errors.fail(in_order(@errors))
    end

    private def required : Array(Error)
      errors = [] of Error
      Trees::TreeName.all.each { |name| required_in(name.tree(@trees), errors, name.inspectable?) }
      @requests.each_mapped do |node, attribute_key, at|
        next if node.removed?
        next unless (node.attachments(attribute_key) || [] of Trees::Attachment).empty?

        name = attribute_key.naming.kebab
        errors << Attributes::RequiredMissingError.new(at, node, name, by_rule: true, inspected: false, mapped: true)
      end
      @requests.each_unfilled do |node, attribute_key, place, at|
        name = attribute_key.naming.kebab
        errors << Attributes::RequiredMissingError.new(at, node, name, by_rule: true, inspected: false, place: place)
      end
      @requests.each do |node, attribute_key, at|
        next if node.removed?
        next if node.attribute_value(attribute_key)

        name = attribute_key.naming.kebab
        errors << Attributes::RequiredMissingError.new(at, node, name, by_rule: true)
      end

      errors
    end

    private def required_in(tree : Trees::Tree, errors : Array(Error), inspected : Bool) : Nil
      if tree.rooted?
        missing(errors, tree.schema.root, nil, inspected) do |key|
          tree.json[key]?.try { |value| !value.raw.nil? } || false
        end
      end
      tree.nodes.each do |node|
        next if node.removed?

        missing(errors, node.node_type, node, inspected) { |key| !node.attribute_value(key).nil? }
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
      node : Trees::Node?,
      inspected : Bool,
      & : String -> Bool
    ) : Nil
      node_type.attributes.each_value do |attribute|
        at = attribute.required || next
        key = attribute.key
        next if key == node_type.id_attribute_key || yield key

        errors << Attributes::RequiredMissingError.new(at, node, key.naming.kebab, inspected: inspected)
      end
    end
  end
end
