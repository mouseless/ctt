module Ctt::Transforming
  struct Replay
    def history(nodes : Array(Trees::Node)) : History
      program.replay(tree.copy, nodes.map(&.index))
    end
  end

  class Result
    getter replay : Replay?

    def export(name : Trees::TreeName) : JSON::Any
      exported = name.tree(self)
      schema = exported.schema

      JSON::Any.new(Exports::TreeExport.new(schema).exported(exported.root))
    end

    def files : Array(Exports::ExportFile)
      errors = [] of Error
      files = exports.flat_map(&.files(self, errors))
      Errors.fail(errors)

      files.index_by(&.path).values
    end

    def reading(name : Trees::TreeName, errors : Array(Error)) : RunState
      tree = name.tree(self)
      read = name.read(self)

      RunState.new(
        tree, tree.index, history, Requests.new, errors, Functions::Earlier.new, config,
        read.try(&.root_node), read.try(&.index),
      )
    end

    def inspect(
      question : Diagnostics::Question,
      limit : Int32 = Output::Explainer::LIMIT,
    ) : Output::Answer
      Output::Inspection.new(self, question, limit).answer
    end
  end
end
