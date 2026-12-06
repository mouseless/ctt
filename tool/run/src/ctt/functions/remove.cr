module Ctt::Functions
  struct Remove
    def self.names?(call : Declarations::Value, node : Trees::Node) : Bool
      ids(call).any?(&.matches?(node))
    end

    def self.keys?(call : Declarations::Value, key : String) : Bool
      ids(call).any?(&.key?(key))
    end

    private def self.ids(call : Declarations::Value) : Array(Selectors::IdSelector)
      call.args.compact_map { |argument| Move.id_selector(argument) }
    end

    def apply(held : Array(JSON::Any)?, values : Array(JSON::Any)) : JSON::Any?
      held.try { |list| JSON::Any.new(list - values) }
    end

    def action : Transforming::Action
      Transforming::Action::Remove
    end
  end
end
