require "../declarations/checker"

module Ctt::Attributes
  struct ValueChecker < Declarations::Checker
    def check : Nil
      block_on_data if syntax.value.kind.block? && declared_anywhere?
      edited = selectors.schema.id?(syntax.property)
      rule.selectors.each do |selector|
        node_type = selectors.named_type_of(selector)
        raise Trees::IdEditedError.new(syntax.position, syntax.property) if edited && node_type.nil?

        given = node_types_given(selector, node_type)
        named = given.any? { |_, attribute| attribute.holds_names? }
        check_names unless named
        given.each do |each, attribute|
          check_attribute(each, attribute, node_type && each, node_type.nil? && named)
        end
      end
    end

    private def declared_anywhere? : Bool
      selectors.schema.node_types_and_root.any?(&.attribute_named(syntax.property))
    end

    private def block_on_data : NoReturn
      value = syntax.value
      types = selectors.given_on(rule) { |given| data_types(given, syntax.property) }
      raise Diagnostics::NotSupportedError.new(value.position, value.text) unless types

      raise TypeMismatchError.new(value.position, syntax.property, types, "a node")
    end

    private def data_types(node_type : Schemas::NodeType, name : String) : Taken?
      attribute = node_type.attribute_named(name) || return nil

      types = attribute.types
      types unless attribute.attribute_type.ref? || types.empty?
    end

    private def node_types_given(
      selector : Syntax::Selector,
      node_type : Schemas::NodeType?,
    ) : Array({Schemas::NodeType, Attribute})
      unless node_type
        families = selectors.families(selector.compounds.last)
        node_types = selectors.members_of(families).try do |members|
          selectors.members_holding(families, members, syntax.property, syntax.position) do |member|
            !member.attribute_named(syntax.property).nil?
          end
        end

        reached = selectors.node_types_of(selector).map(&.keyword).to_set
        node_types ||= selectors.schema.node_types.values.select { |any| reached.includes?(any.keyword) }

        return node_types.compact_map do |any|
          any.attribute_named(syntax.property).try { |attribute| {any, attribute} }
        end
      end

      node_type.check_name(syntax.property, syntax.position)
      attribute = node_type.attribute_named(syntax.property, syntax.exact) || raise UnknownAttributeError.new(
        syntax.position,
        node_type.keyword,
        syntax.property,
        node_type.attribute_names,
      )

      [{node_type, attribute}]
    end

    private def check_attribute(
      node_type : Schemas::NodeType,
      attribute : Attribute,
      named : Schemas::NodeType?,
      typeless_names : Bool,
    ) : Nil
      edited = selectors.schema.id?(syntax.property)
      raise Trees::IdEditedError.new(syntax.position, syntax.property) if edited

      auto = value.checked_auto?(typeless_names || attribute.holds_names?)

      if attribute.attribute_type.ref?
        return CrossLinks::RefChecker.new(syntax, value, selectors).check(node_type, attribute, auto)
      end

      checking = calls(named, syntax.place).copy_with(listing: listing(attribute))
      values.each { |each| each.as?(Declarations::Values::Json).try(&.check_call(checking)) }
      values.skip(1).select(&.kind.call?).each do |listed|
        Functions.check(listed, checking)
        check_call(listed, node_type, attribute) if listed.reading
      end
      if value.reading
        Functions.check(value, checking)
        check_call(value, node_type, attribute)
      elsif value.kind.call?
        function = value.checked_list || Functions.unbuilt(value)
        if function.is_a?(Functions::Remove) && checking.read_tree && Functions::Remove.finds?(value)
          raise Extensions::FillOutsideMapError.new(value.position, syntax.property, value.text, values: true)
        end

        function.check(syntax, value, attribute, checking)
      end
      return if value.list.is_a?(Functions::ReorderingFunction)
      return if value.list.is_a?(Functions::Remove) && attribute.collection.hash?

      if attribute.collection.hash?
        loose = auto || syntax.place.try(&.loose)
        check_entries(attribute.data_types, checking) unless loose
      elsif !auto
        types = attribute.data_types
        check_literals(types, typeless_names, attribute) unless types.empty?
      end

      attribute.empty_value(syntax) if value.kind.empty?
    end

    private def listing(attribute : Attribute) : Functions::Listing
      Functions::Listing.new(attribute.item_types, syntax.property, syntax)
    end

    private def check_literals(types : Array(DataType), named : Bool, attribute : Attribute) : Nil
      keyed = attribute.union.try(&.keyed_type(selectors.schema)).try(&.keyword)
      values.each(&.check_literal(syntax, types, named: named, keyed: keyed))
    end

    private def check_entries(
      types : Array(DataType),
      checking : Functions::Checking,
    ) : Nil
      values.each do |value|
        if value.kind.entry?
          value.args.each { |part| Functions.check(part, checking) if part.kind.call? }
          check_part(value.args.first, Functions::TextFunction::TEXT, checking, key: true)
          check_part(value.args.last, types, checking)

          next value.args.last.check_literal(syntax, types)
        end
        next if value.kind.none? || value.kind.empty? || value.reading

        given = value.literal_type.try(&.shown) || value.to_s

        raise Collections::EntriesExpectedError.new(value.position, syntax.property, given)
      end
    end

    private def check_part(
      part : Declarations::Value,
      types : Array(DataType),
      checking : Functions::Checking,
      key : Bool = false,
    ) : Nil
      return unless part.reading

      ([part] + part.fallbacks).each do |read|
        given = read.given(checking) || next
        shown = given.node.try(&.naming.article) || (key ? key_misfit(given) : listed(given)) || next
        if key
          tip = Functions.tip(read, given, Functions::TextFunction::TEXT, shown)
          raise KeyMismatchError.new(part.position, syntax.property, shown, tip)
        end

        raise TypeMismatchError.new(part.position, syntax.property, types, shown)
      end
    end

    private def listed(given : Functions::Given) : String?
      "a list" if given.shape.list? || given.shape.hash?
    end

    private def key_misfit(given : Functions::Given) : String?
      return "a list" if given.shape.list? || given.shape.hash?

      given.misfit_value(Functions::TextFunction::TEXT).try(&.shown)
    end

    private def check_call(
      call : Declarations::Value,
      node_type : Schemas::NodeType,
      attribute : Attribute,
    ) : Nil
      checking = calls(node_type, syntax.place).copy_with(listing: listing(attribute))
      call.given(checking).try { |given| check_data(call, given, attribute) }
      call.fallbacks.each do |fallback|
        next check_call(fallback, node_type, attribute) if fallback.reading

        named = fallback.given(checking).try { |given| given if given.reaches_nodes? }
        next check_data(call, named, attribute) if named

        fallback.check_literal(syntax, attribute.data_types, call)
      end
    end

    private def check_data(
      call : Declarations::Value,
      given : Functions::Given,
      attribute : Attribute,
    ) : Nil
      types = attribute.data_types
      collection = attribute.collection
      node = given.node.try { |keyword| keyword.naming.article }
      shown = node || given.shown_misfit(collection, types)
      return warn_mixed(call, given, attribute) unless shown
      if !node && attribute.json? && collection.single?
        raise JsonExpectedError.new(call.position, syntax.property, shown, call.to_s)
      end

      entries = given.shape.hash? || given.shape.entry?
      raise Collections::EntriesExpectedError.new(call.position, syntax.property, shown) if collection.hash? && !entries

      misfit = given.misfit_value(types) unless node
      if misfit.is_a?(EnumType) && attribute.holds_names?
        raise TypeMismatchError.new(call.position, syntax.property, types, misfit.shown_listed, listed: true)
      end
      tip = Functions.tip(call, given, types, shown)

      raise TypeMismatchError.new(call.position, syntax.property, attribute.data_types, shown, tip)
    end

    private def warn_mixed(call : Declarations::Value, given : Functions::Given, attribute : Attribute) : Nil
      given.node_or_warn(call, syntax.property, selectors)
      shown = given.mixed_value(attribute.data_types) || return

      given.warn_mixed(call, shown, syntax.property, selectors)
    end

    def computed? : Bool
      values.any?(&.computed?)
    end

    private def check_names : Nil
      values.skip(1).each(&.check_quoted)
    end
  end
end
