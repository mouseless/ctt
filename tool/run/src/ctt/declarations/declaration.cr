module Ctt::Declarations
  abstract struct Declaration
    abstract def run(node : Trees::Node, state : Transforming::RunState) : Nil

    def default? : Bool
      !(syntax.default || syntax.value.default).nil?
    end

    def keep(node : Trees::Node, state : Transforming::RunState) : Nil
      state.history.start_attribute(node, name)
      state.history.record(node, self, kept_action, value || syntax.value.to_s, unchanged: true, kept: true)
    end

    def kept_action : Transforming::Action
      Transforming::Action::Edit
    end

    def paths(node : Trees::Node) : Array(Int32)
      rule.selectors.each_index.select { |at| rule.selectors[at].structural.matches?(node) }.to_a
    end
  end
end
