module Ctt::Imports
  class JsonPlaces
    alias Step = String | Int32
    alias At = {Int32, Int32}

    class Entry
      getter at : At
      getter entries : Array({String, At, Entry})?
      getter items : Array(Entry)?

      def initialize(@at : At, @entries : Array({String, At, Entry})? = nil, @items : Array(Entry)? = nil)
      end

      def step(step : Step) : {At, Entry}?
        if step.is_a?(String)
          entry = entries.try(&.reverse_each.find { |key, _, _| key == step }) || return nil

          return {entry[1], entry[2]}
        end

        entries.try { |held| return held[step]?.try { |_, key_at, child| {key_at, child} } }
        items.try(&.[step]?).try { |child| {child.at, child} }
      end
    end

    @root : Entry?
    @holders : Hash(UInt64, Entry)?

    def initialize(@text : String)
    end

    def at(steps : Array(Step), on_key : Bool = false) : At
      from(root, steps, on_key)
    end

    def at(
      content : Trees::Value,
      holder : Hash(String, Trees::Value)?,
      steps : Array(Step),
      on_key : Bool = false,
    ) : At?
      return at(steps, on_key) unless holder

      entry = holders(content)[holder.object_id]? || return nil
      from(entry, steps, on_key)
    end

    def holds?(content : Trees::Value, holder : Hash(String, Trees::Value), steps : Array(Step)) : Bool
      entry = holders(content)[holder.object_id]? || return false

      steps.each { |step| entry = (entry.step(step) || return false)[1] }

      true
    end

    private def from(entry : Entry, steps : Array(Step), on_key : Bool) : At
      at = entry.at
      steps.each_with_index do |step, index|
        key_at, entry = entry.step(step) || break
        at = on_key && index == steps.size - 1 ? key_at : entry.at
      end

      at
    end

    private def root : Entry
      @root ||= begin
        entry = read(JSON::PullParser.new(@text))

        entry.entries || entry.items ? entry : Entry.new(start)
      end
    end

    private def start : At
      before = @text.chomp(@text.lstrip)

      {before.count('\n') + 1, before.size - (before.rindex('\n') || -1)}
    end

    private def holders(content : Trees::Value) : Hash(UInt64, Entry)
      @holders ||= begin
        found = {} of UInt64 => Entry
        walk(content, root, found)

        found
      end
    end

    private def walk(value : Trees::Value, entry : Entry, found : Hash(UInt64, Entry)) : Entry
      if (object = value.as_h?) && (entries = entry.entries)
        found[object.object_id] = entry
        entries.map! { |key, at, child| {key, at, object[key]?.try { |held| walk(held, child, found) } || child} }
      elsif list = value.as_a?
        entry = Entry.new(entry.at, items: [entry]) unless entry.items
        entry.items.try &.each_with_index do |child, index|
          list[index]?.try { |held| walk(held, child, found) }
        end
      end

      entry
    end

    private def read(pull : JSON::PullParser) : Entry
      at = pull.location
      case pull.kind
      when .begin_object?
        entries = [] of {String, At, Entry}
        pull.read_begin_object
        until pull.kind.end_object?
          key_at = pull.location
          key = pull.read_object_key
          entries << {key, key_at, read(pull)}
        end
        pull.read_end_object

        Entry.new(at, entries: entries)
      when .begin_array?
        items = [] of Entry
        pull.read_begin_array
        until pull.kind.end_array?
          items << read(pull)
        end
        pull.read_end_array

        Entry.new(at, items: items)
      else
        pull.skip

        Entry.new(at)
      end
    end
  end
end
