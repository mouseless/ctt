module Ctt::Transforming
  class RunChecks
    def initialize(
      @tree : Trees::Tree,
      @requested : Hash({Trees::Node, String}, Position),
      @errors : Array(Error),
      @misses : Array(Error),
      @warnings : Array(Diagnostics::Diagnostic),
    )
    end

    getter warnings : Array(Diagnostics::Diagnostic)

    def check : Nil
      Errors.fail(in_order(@errors + @misses + required), @warnings)
    end

    def check_rules : Nil
      Errors.fail(in_order(@errors))
    end

    private def required : Array(Error)
      errors = [] of Error
      @tree.schema.try do |schema|
        missing(errors, schema.root, nil) { |key| @tree.json[key]?.try { |value| !value.raw.nil? } || false }
      end
      @tree.nodes.each do |node|
        next unless node.attached?

        missing(errors, node.node_type, node) { |key| !node.attribute_value(key).nil? }
      end

      @requested.each do |(node, attribute_key), at|
        next unless node.attached?
        next if node.attribute_value(attribute_key)

        name = attribute_key.naming.kebab
        errors << Attributes::RequiredMissingError.new(at, node, name, by_rule: true)
      end

      errors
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
      & : String -> Bool
    ) : Nil
      node_type.attributes.each_value do |attribute|
        at = attribute.required || next
        key = attribute.key
        next if key == node_type.id_attribute_key || yield key

        errors << Attributes::RequiredMissingError.new(at, node, key.naming.kebab)
      end
    end
  end
end
