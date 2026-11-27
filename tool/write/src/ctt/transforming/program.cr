module Ctt::Transforming
  class Program
    def replay(source : Trees::Tree, indexes : Array(Int32)) : History
      history = History.new(rules, false, indexes.compact_map { |index| source.nodes[index]? })
      execute(source_steps, source, NodeIndex.new(source.nodes, source.root_node), history, Requests.new)

      history
    end
  end
end
