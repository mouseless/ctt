module Ctt::Transforming
  enum Phase
    Custom
    Build
    Configure
  end

  record ResolvedOrder, tier : String, level : String, offset : Int32, global : Bool, anchor : String? = nil

  class Layers
    TIERS    = ["main"]
    LEVELS   = ["base"]
    BUILT_IN = ResolvedOrder.new("main", "base", 0, false)

    AXIS_TIER  = "tier"
    AXIS_LEVEL = "level"

    MISSING_ENTRY = "missing-index-entry"

    LEVEL_SPAN = Parsing::OrderText::OFFSETS.size.to_i64 + 1
    GLOBAL     = "G"
    ANCHORS    = {"absolutemin" => "AN", "min" => "MN", "max" => "MX", "absolutemax" => "AX"}

    getter tiers : Array(String) = TIERS.dup
    getter levels : Array(String) = LEVELS.dup
    getter warnings = [] of Diagnostics::Diagnostic

    def initialize(entries : Array(Syntax::LayerEntry))
      errors = [] of Error
      entries.each { |entry| Diagnostics::Collecting.collect(errors) { place(entry) } }
      Errors.fail(errors)
    end

    def resolve(base : ResolvedOrder, spec : Syntax::OrderSpec?) : ResolvedOrder
      return base unless spec
      raise InsideGlobalError.new(spec.words.first?.try(&.position) || spec.position) if base.global && !spec.global

      tier, level = base.tier, base.level
      named = Set(String).new
      spec.words.each do |word|
        if tiers.includes?(word.text)
          raise SecondLayerError.new(word.position, AXIS_TIER, word.text) if named.includes?(AXIS_TIER)
          raise TierAfterLevelError.new(word.position) if named.includes?(AXIS_LEVEL)

          tier = word.text
          named << AXIS_TIER
        elsif levels.includes?(word.text)
          raise SecondLayerError.new(word.position, AXIS_LEVEL, word.text) if named.includes?(AXIS_LEVEL)

          level = word.text
          named << AXIS_LEVEL
        else
          raise UnknownLayerError.new(word.position, word.text, tiers + levels)
        end
      end

      ResolvedOrder.new(tier, level, spec.offset || base.offset, base.global || spec.global, spec.anchor || base.anchor)
    end

    def value(order : ResolvedOrder, phase : Phase) : Int64
      return order.offset.to_i64 if order.global

      size = levels.size
      tier = tiers.index!(order.tier) * Phase.values.size * size
      index = tier + phase.value * size + levels.index!(order.level)
      zero = 2 * size + (size - 1) // 2

      (index - zero).to_i64 * LEVEL_SPAN + order.offset
    end

    def name(order : ResolvedOrder, phase : Phase) : String
      anchor = order.anchor if order.global
      return "#{GLOBAL}#{ANCHORS[anchor]}#{"%+05d" % (order.offset - Parsing::OrderText::GLOBAL_ANCHORS[anchor])}" if anchor

      "#{order.tier[0].upcase}#{mark(phase)}#{order.level[0].upcase}#{"%+05d" % order.offset}"
    end

    private def mark(phase : Phase) : Char
      case phase
      in .custom?    then '·'
      in .build?     then '±'
      in .configure? then '~'
      end
    end

    private def place(entry : Syntax::LayerEntry) : Nil
      tier = entry.axis == AXIS_TIER
      list, other = tier ? {@tiers, @levels} : {@levels, @tiers}
      if other.includes?(entry.name)
        raise LayerOnBothAxesError.new(entry.position, entry.name, tier ? AXIS_LEVEL : AXIS_TIER)
      end

      list.delete(entry.name)
      insert(list, entry, entry.index)
    end

    private def insert(list : Array(String), entry : Syntax::LayerEntry, index : Syntax::LastIndex) : Nil
      list << entry.name
    end

    private def insert(list : Array(String), entry : Syntax::LayerEntry, index : Syntax::PlaceIndex) : Nil
      list.insert(Math.min(index.place - 1, list.size), entry.name)
    end

    private def insert(list : Array(String), entry : Syntax::LayerEntry, index : Syntax::AfterIndex) : Nil
      next_to(list, entry, index, 1)
    end

    private def insert(list : Array(String), entry : Syntax::LayerEntry, index : Syntax::BeforeIndex) : Nil
      next_to(list, entry, index, 0)
    end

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
      warning = Diagnostics::Diagnostic::SEVERITY_WARNING
      @warnings << Diagnostics::Diagnostic.at(index.position, warning, problem, code: MISSING_ENTRY)
      list << entry.name
    end
  end
end
