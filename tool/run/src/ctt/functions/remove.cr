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

    def edit(
      items : Trees::Items?,
      values : Array(Trees::Value),
      call : Declarations::Value,
      context : Context,
    ) : Trees::Items? | Error
      held = items || return nil
      taken = values.to_set
      held.substitute do |item|
        next nil unless item.is_a?(Trees::Entry)
        next nil unless taken.includes?(item.value) || item.key.try { |key| Remove.keys?(call, key) }

        [] of Trees::Item
      end
      held
    end

    def action : Transforming::Action
      Transforming::Action::Remove
    end
  end
end
