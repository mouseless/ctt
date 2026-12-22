module Ctt::Exports
  record ExportFile, path : String, json : JSON::Any, position : Position

  abstract struct Export
    abstract def files(result : Transforming::Result, errors : Array(Error)) : Array(ExportFile)
  end

  struct PathExport
    def files(result : Transforming::Result, errors : Array(Error)) : Array(ExportFile)
      [ExportFile.new(path.text, result.export(tree), path.position)]
    end
  end

  struct RulesExport
    def files(result : Transforming::Result, errors : Array(Error)) : Array(ExportFile)
      state = result.reading(tree, errors)
      written = {} of String => Trees::Node

      rules.flat_map(&.files(state, written))
    end
  end

  struct ExportRule
    def files(state : Transforming::RunState, written : Hash(String, Trees::Node)) : Array(ExportFile)
      Selectors::Search.new(state.index).hits(rule).reject(&.removed?).compact_map do |node|
        Diagnostics::Collecting.collect(state.errors) { file(node, state, written) }
      end
    end

    private def file(
      node : Trees::Node,
      state : Transforming::RunState,
      written : Hash(String, Trees::Node),
    ) : ExportFile?
      path = path(node, state)
      json = exported(node, state.tree.schema) || return nil
      written[path]?.try { |first| raise ExportFileClashError.new(at, path, named(first), named(node)) }
      written[path] = node

      ExportFile.new(path, json, at)
    end

    private def path(node : Trees::Node, state : Transforming::RunState) : String
      path = file.evaluate(state.context(rule, node)).value.try(&.as_s?) || raise NoPathError.new(at, named(node))
      Parsing::OutPath.problem(path, at).try do |problem|
        raise BuiltPathError.new(at, problem.diagnostic.problem, named(node))
      end

      path
    end

    private def exported(node : Trees::Node, schema : Schemas::Schema) : JSON::Any?
      held = TreeExport.new(schema, node).exported(node)
      part = rule.selectors.find(&.matches?(node)).try(&.compounds.last.pseudo_node) || return JSON::Any.new(held)

      node.node_type.attribute_named(part.name).try { |attribute| held[attribute.key]? }
    end

    private def at : Position
      file.syntax.position
    end

    private def named(node : Trees::Node) : String
      Attributes::RequiredMissingError.named(node)
    end
  end
end
