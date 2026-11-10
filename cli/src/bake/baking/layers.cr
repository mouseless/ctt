module Bake::Baking
  record ResolvedOrder, tier : String, level : String, offset : Int32, global : Bool

  # Tiers and levels, in order, and how a resolved order turns into a sortable
  # value and a name.
  class Layers
    TIERS     = ["main"]
    LEVELS    = ["base"]
    BUILD     = "build"
    CONFIGURE = "configure"
    PHASES    = {BUILD => '±', CONFIGURE => '~'}
    BUILT_IN  = ResolvedOrder.new("main", "base", 0, false)
    SLOT_SPAN = 10_000_i64
    UNPLACED  = "???"

    AXIS_TIER  = "tier"
    AXIS_LEVEL = "level"

    PLACE_FIRST  = "first"
    PLACE_BEFORE = "before"
    PLACE_AFTER  = "after"

    getter tiers : Array(String) = TIERS.dup
    getter levels : Array(String) = LEVELS.dup
    getter warnings = [] of Diagnostics::Diagnostic

    def initialize(entries : Array(Syntax::LayerEntry))
      entries.each { |entry| place(entry) }
    end

    def resolve(base : ResolvedOrder, spec : Syntax::OrderSpec?) : ResolvedOrder
      return base unless spec

      tier, level = base.tier, base.level
      spec.words.each do |word|
        if tiers.includes?(word.text)
          tier = word.text
        elsif levels.includes?(word.text)
          level = word.text
        else
          raise UnknownLayerError.new(word.position, word.text, tiers + levels)
        end
      end

      ResolvedOrder.new(tier, level, spec.offset || base.offset, base.global || spec.global)
    end

    # Slots run tier, then phase, then level, 10,000 apart, with the first
    # tier's middle level configure at zero. A global order is its offset.
    def value(order : ResolvedOrder, phase : String) : Int64
      return order.offset.to_i64 if order.global

      size = levels.size
      index = tiers.index!(order.tier) * 2 * size + PHASES.keys.index!(phase) * size + levels.index!(order.level)
      zero = size + (size - 1) // 2

      (index - zero).to_i64 * SLOT_SPAN + order.offset
    end

    # Most significant first, as orders sort: tier, phase, level, offset.
    def name(order : ResolvedOrder, phase : String) : String
      letters = order.global ? UNPLACED : "#{order.tier[0].upcase}#{PHASES[phase]}#{order.level[0].upcase}"

      "#{letters}#{"%+05d" % order.offset}"
    end

    private def place(entry : Syntax::LayerEntry) : Nil
      tier = entry.axis == AXIS_TIER
      list, other = tier ? {@tiers, @levels} : {@levels, @tiers}
      raise LayerAxisError.new(entry.position, entry.name, tier ? AXIS_LEVEL : AXIS_TIER) if other.includes?(entry.name)

      list.delete(entry.name)
      target = entry.target
      at = entry.target_position
      case entry.placement
      when PLACE_FIRST
        list.unshift(entry.name)
      when PLACE_BEFORE, PLACE_AFTER
        index = target.try { |name| list.index(name) }
        if index
          list.insert(entry.placement == PLACE_BEFORE ? index : index + 1, entry.name)
        else
          if at
            @warnings << Diagnostics::Diagnostic.at(
              at,
              Diagnostics::Diagnostic::WARNING,
              "no layer '#{target}'; '#{entry.name}' goes last",
            )
          end
          list << entry.name
        end
      else
        list << entry.name
      end
    end
  end
end
