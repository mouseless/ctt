module Ctt::Transforming
  class RunChecks
    def initialize(
      @tree : Domain::Tree,
      @requested : Hash({Domain::Node, String}, Position),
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
        schema.root.required.each do |field, at|
          next if @tree.json[field]?.try { |value| !value.raw.nil? }

          errors << RequiredMissingError.new(at, nil, Domain::Naming.kebab(field))
        end
      end

      @tree.nodes.each do |node|
        next unless node.attached?

        node.node_type.required.each do |field, at|
          next if field == node.node_type.id_field

          errors << RequiredMissingError.new(at, node, Domain::Naming.kebab(field)) unless node.field(field)
        end
      end

      @requested.each do |(node, field), at|
        next unless node.attached?
        next if node.field(field)

        errors << RequiredMissingError.new(at, node, Domain::Naming.kebab(field), by_rule: true)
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
  end
end
