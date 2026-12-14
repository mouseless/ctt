module Ctt::Selectors
  class ShortNames
    record Around, types : Array(String) = [] of String, sources : Array(String) = [] of String do
      def +(other : Around) : Around
        Around.new(types + other.types, sources + other.sources)
      end
    end

    @reading_source : ShortNames?

    def initialize(@types : Schemas::InlineTypes, @sources : Schemas::InlineTypes?)
    end

    def resolve(blocks : Array(Syntax::Rules)) : Array(Syntax::Rules)
      return blocks unless @types.any? || @sources.try(&.any?)

      blocks.map do |block|
        block.copy_with(rules: block.rules.map { |rule| resolve(rule) })
      end
    end

    private def resolve(rule : Syntax::Rule) : Syntax::Rule
      resolved = rule.selectors.map { |selector| resolved(selector) }
      node = resolved.sum(Around.new, &.[1])
      declarations = rule.declarations.map do |declaration|
        declaration.copy_with(values: declaration.values.map { |value| typed(resolve(value, node), node) })
      end

      rule.copy_with(selectors: resolved.map(&.[0]), declarations: declarations)
    end

    private def typed(value : Syntax::Value, node : Around) : Syntax::Value
      return named(value, node) if value.kind.name? && !value.auto? && !value.exact

      type = value.type_name || return value
      value.copy_with(args: value.args.map { |arg| arg == type ? named(arg, node) : arg })
    end

    private def named(value : Syntax::Value, node : Around) : Syntax::Value
      value.copy_with(text: @types.named(value.text, node.types.reverse))
    end

    private def resolve(value : Syntax::Value, node : Around) : Syntax::Value
      return value if value.args.empty? && value.selectors.empty? && value.from.empty?

      value.copy_with(
        args: value.args.map { |arg| resolve(arg, node) },
        selectors: value.selectors.map { |selector| read(selector, node) },
        from: value.from.map { |from| resolve(from, node) },
      )
    end

    protected def resolved(selector : Syntax::Selector, around : Around = Around.new) : {Syntax::Selector, Around}
      before = around
      last = Around.new
      compounds = selector.compounds.map_with_index do |compound, index|
        unless index.zero?
          before = case compound.combinator
                   in Syntax::Descendant, Syntax::Child then before + last
                   in Syntax::Sibling                   then before
                   in Syntax::Cross                     then Around.new
                   end
        end
        typed = typed(compound, before)
        last = own(typed)
        logical(typed, before + last)
      end

      {selector.copy_with(compounds: compounds), before + last}
    end

    private def typed(compound : Syntax::Compound, around : Around) : Syntax::Compound
      compound.copy_with(simple_selectors: compound.simple_selectors.map { |simple| typed(simple, around) })
    end

    private def typed(simple : SimpleSelector, around : Around) : SimpleSelector
      simple
    end

    private def typed(type : TypeSelector, around : Around) : SimpleSelector
      TypeSelector.new(named(type, around), type.position, type.pseudo?, type.long?)
    end

    private def typed(item : ItemSelector, around : Around) : SimpleSelector
      type = item.type || return item
      ItemSelector.new(item.position, item.default, @types.named(type, around.types.reverse))
    end

    private def named(type : TypeSelector, around : Around) : String
      return @types.named(type.name, around.types.reverse) unless type.pseudo?

      @sources.try(&.named(type.name, around.sources.reverse)) || type.name
    end

    private def own(compound : Syntax::Compound) : Around
      types = compound.simple_selectors.compact_map(&.as?(TypeSelector))
      items = compound.simple_selectors.compact_map { |simple| simple.as?(ItemSelector).try(&.type) }
      Around.new(types.compact_map(&.node_type_name) + items, types.compact_map(&.source_type_name))
    end

    private def logical(compound : Syntax::Compound, around : Around) : Syntax::Compound
      compound.copy_with(simple_selectors: compound.simple_selectors.map do |simple_selector|
        logical = simple_selector.as?(LogicalSelector)
        next simple_selector unless logical

        next logical.mapped { |selector| resolved(selector)[0] }.as(SimpleSelector) if logical.target?

        logical.mapped { |selector| read(selector, around) }.as(SimpleSelector)
      end)
    end

    private def read(selector : Syntax::Selector, around : Around) : Syntax::Selector
      start = @sources ? Around.new(around.sources) : around
      reading_source.resolved(selector, start)[0]
    end

    private def reading_source : ShortNames
      @reading_source ||= @sources.try { |sources| ShortNames.new(sources, nil) } || self
    end
  end
end
