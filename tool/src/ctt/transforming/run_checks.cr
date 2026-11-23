module Ctt::Transforming
  # What a run found wrong: the rules' errors, collected as they ran, and
  # its end-of-run checks, every rule hitting a node and every required
  # attribute given. A build fails on all; inspect only on the rules', so it
  # still answers why a rule missed or an attribute is missing.
  class RunChecks
    def initialize(
      @tree : Domain::Tree,
      @requested : Hash({Domain::Node, String}, Position),
      @errors : Array(Error),
      @misses : Array(Error),
    )
    end

    def check : Nil
      Errors.fail(in_order(@errors + @misses + required))
    end

    def check_rules : Nil
      Errors.fail(in_order(@errors))
    end

    # Every required attribute has a value by the end, and every one an
    # `auto` asked for, each missing one reported where it's declared or
    # asked for; a missing ID is generated, never missing.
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

    # As errors come: a file's, with no line, first, then each sheet's by
    # line, sheets as they first come.
    private def in_order(errors : Array(Error)) : Array(Error)
      files = {} of String => Int32
      errors.each_with_index.to_a.sort_by! do |error, index|
        at = error.diagnostic
        {at.line ? 1 : 0, files[at.file] ||= files.size, at.line || 0, at.column || 0, index}
      end.map(&.[0])
    end
  end
end
