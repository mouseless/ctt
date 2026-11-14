module Ctt::Transforming
  record ResolvedOrder, tier : String, level : String, offset : Int32, global : Bool

  # Tiers and levels, in order, and how a resolved order turns into a sortable
  # value and a name.
  class Layers
    # The built-in entries, and the order a rule with none takes.
    TIERS    = ["main"]
    LEVELS   = ["base"]
    BUILT_IN = ResolvedOrder.new("main", "base", 0, false)

    PHASE_BUILD     = "build"
    PHASE_CONFIGURE = "configure"
    PHASES          = {PHASE_BUILD => '±', PHASE_CONFIGURE => '~'}

    AXIS_TIER  = "tier"
    AXIS_LEVEL = "level"

    # An index naming no entry: a warning's code.
    MISSING_ENTRY = "missing-index-entry"

    # A level's span: its offsets, and one more, so neighbours never meet.
    LEVEL_SPAN = Parsing::TokenNonterminals::OFFSETS.size.to_i64 + 1
    # How a global order names its place, which isn't a tier or a level.
    UNPLACED = "???"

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

    # Levels run tier, then phase, then level, a level's span apart, the first
    # tier's middle level configure at zero. A global order is its offset.
    def value(order : ResolvedOrder, phase : String) : Int64
      return order.offset.to_i64 if order.global

      size = levels.size
      index = tiers.index!(order.tier) * 2 * size + PHASES.keys.index!(phase) * size + levels.index!(order.level)
      zero = size + (size - 1) // 2

      (index - zero).to_i64 * LEVEL_SPAN + order.offset
    end

    # Most significant first, as orders sort: tier, phase, level, offset.
    def name(order : ResolvedOrder, phase : String) : String
      letters = order.global ? UNPLACED : "#{order.tier[0].upcase}#{PHASES[phase]}#{order.level[0].upcase}"

      "#{letters}#{"%+05d" % order.offset}"
    end

    # An entry on its axis, defined again moved; a name on both axes fails.
    private def place(entry : Syntax::LayerEntry) : Nil
      tier = entry.axis == AXIS_TIER
      list, other = tier ? {@tiers, @levels} : {@levels, @tiers}
      if other.includes?(entry.name)
        raise LayerOnBothAxesError.new(entry.position, entry.name, tier ? AXIS_LEVEL : AXIS_TIER)
      end

      list.delete(entry.name)
      insert(list, entry, entry.index)
    end

    private def insert(list : Array(String), entry : Syntax::LayerEntry, index : Syntax::FirstIndex) : Nil
      list.unshift(entry.name)
    end

    private def insert(list : Array(String), entry : Syntax::LayerEntry, index : Syntax::LastIndex) : Nil
      list << entry.name
    end

    private def insert(list : Array(String), entry : Syntax::LayerEntry, index : Syntax::AfterIndex) : Nil
      next_to(list, entry, index, 1)
    end

    private def insert(list : Array(String), entry : Syntax::LayerEntry, index : Syntax::BeforeIndex) : Nil
      next_to(list, entry, index, 0)
    end

    # Right after or before the entry the index names, `shift` 1 or 0 past
    # it; with no such entry, last, warned at the name.
    private def next_to(
      list : Array(String),
      entry : Syntax::LayerEntry,
      index : Syntax::AfterIndex | Syntax::BeforeIndex,
      shift : Int32,
    ) : Nil
      if found = list.index(index.target)
        return list.insert(found + shift, entry.name)
      end

      hint = Diagnostics::Hint.for(index.target, list)
      problem = "no #{entry.axis} '#{index.target}', so '#{entry.name}' goes last#{hint}"
      warning = Diagnostics::Diagnostic::WARNING
      @warnings << Diagnostics::Diagnostic.at(index.position, warning, problem, code: MISSING_ENTRY)
      list << entry.name
    end
  end
end
