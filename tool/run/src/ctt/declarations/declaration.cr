module Ctt::Declarations
  abstract class Declaration
    getter? computed_rule : Bool { rule.computed? }

    abstract def run(node : Trees::Node, state : Transforming::RunState) : Nil

    def rule_kind(tree_name : Trees::TreeName) : String
      tree_name.rule_kind
    end

    def implied?(target_rules : Set(Position)) : Bool
      false
    end

    def maps? : Bool
      false
    end

    def sets_custom? : Bool
      false
    end

    def on_loaded?(node : Trees::Node, read_root : Trees::Node?) : Bool
      !read_root.nil? && node.attachment.nil?
    end

    def place_at(node : Trees::Node, state : Transforming::RunState, rank : Int32? = nil) : Syntax::ContentPlace?
      place = syntax.place || return nil
      context = state.context(self, node)

      place.at(node, rank ? context.copy_with(rank: rank) : context)
    end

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
