module Ctt::Functions
  struct Remove
    def self.names?(call : Declarations::Value, node : Trees::Node) : Bool
      ids(call).any?(&.matches?(node))
    end

    def self.keys?(call : Declarations::Value, key : String) : Bool
      ids(call).any?(&.key?(key))
    end

    private def self.ids(call : Declarations::Value) : Array(Selectors::IdSelector)
      call.args.compact_map { |argument| Move.id_selector(argument.syntax) }
    end

    def edit(
      items : Trees::Items?,
      values : Array(Trees::Value),
      call : Declarations::Value,
      context : Context,
    ) : Trees::Items? | Error
      held = items || return nil
      taken = values.to_set
      entries = entries(held, call, context)
      return entries if entries.is_a?(Error)

      held.substitute do |item|
        next nil unless item.is_a?(Trees::Entry)
        next nil unless taken.includes?(item.value) || item.key.try { |key| entries.includes?({key, item.value}) }

        [] of Trees::Item
      end
      held
    end

    private def entries(
      held : Trees::Items,
      call : Declarations::Value,
      context : Context,
    ) : Set(Entry) | Error
      entries = Set(Entry).new
      held.all.each do |item|
        entry = item.as?(Trees::Entry) || next
        key = entry.key || next
        entries << {key, entry.value} if Remove.keys?(call, key)
      end
      call.args.each do |argument|
        next unless argument.kind.call?

        result = argument.evaluate(context)
        result.error.try { |error| return error }
        result.listed.each { |item| item.as?(Trees::Entry).try(&.pair).try { |pair| entries << pair } }
      end
      entries
    end

    def action : Transforming::Action
      Transforming::Action::Remove
    end
  end
end
