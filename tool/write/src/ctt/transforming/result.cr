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

      JSON::Any.new(Exports::TreeExport.new(schema, exported.nodes).exported(exported.json, schema.root))
    end

    def inspect(
      question : Diagnostics::Question,
      limit : Int32 = Output::Explainer::LIMIT,
    ) : Output::Answer
      Output::Inspection.new(self, question, limit).answer
    end
  end
end
