module Ctt::Transforming
  class Program
    def replay(source : Trees::Tree, indexes : Array(Int32)) : History
      watched = indexes.compact_map { |index| source.nodes[index]? }
      history = History.new(rules, false, MissSnapshots.new(watched, rules))
      execute(source_declarations, source, NodeIndex.new(source.nodes, source.root_node), history, Requests.new)

      history
    end
  end
end
