module Ctt::Functions
  enum GivenShape
    Value
    List
    Hash
    Entry
  end

  record Given,
    node : String? = nil,
    values : Array(Attributes::DataType)? = nil,
    shape : GivenShape = GivenShape::Value,
    either : Bool = false,
    several : Bool = false,
    or_node : String? = nil,
    members : Array(Attributes::NodesMember)? = nil do
    NODE  = "node"
    VALUE = "a value"
    ENTRY = "a hash entry"

    SHAPES = {
      Attributes::Collection::Single => GivenShape::Value,
      Attributes::Collection::List   => GivenShape::List,
      Attributes::Collection::Hash   => GivenShape::Hash,
    }

    def self.nodes(keyword : String) : Given
      Given.new(node: keyword)
    end

    def self.values(
      types : Array(Attributes::DataType),
      shape : GivenShape = GivenShape::Value,
    ) : Given
      Given.new(values: types, shape: shape)
    end

    def self.text(
      shape : GivenShape = GivenShape::Value,
    ) : Given
      values([Attributes::StringType.new.as(Attributes::DataType)], shape)
    end

    def self.either : Given
      Given.new(either: true)
    end

    def self.read(attribute : Attributes::Attribute, schema : Schemas::Schema) : Given
      given = read_held(attribute, schema)

      members = attribute.union.try(&.nodes_members) || return given
      return given if members.empty?

      given.copy_with(members: members)
    end

    private def self.read_held(attribute : Attributes::Attribute, schema : Schemas::Schema) : Given
      attribute.union.try { |union| union.kind.read(union, attribute, schema).try { |given| return given } }
      return values(attribute.data_types, SHAPES[attribute.collection]) if attribute.holds_values?

      return pointed(attribute.pointing.not_nil!) if attribute.attribute_type.ref?

      nodes(keyword(attribute, schema) || attribute.held_keywords.first)
    end

    private def self.pointed(pointing : Attributes::NodesMember) : Given
      family = pointing.as?(Attributes::FamilyMember) || return nodes(pointing.keyword)

      Given.new(node: family.keyword, members: [family] of Attributes::NodesMember)
    end

    def self.keyword(attribute : Attributes::Attribute, schema : Schemas::Schema) : String?
      held = schema.node_types(attribute)
      return NODE if held.size > 1

      held.first?.try(&.keyword)
    end

    def node_or_warn(call : Declarations::Value, attribute : String, selectors : Selectors::SelectorChecker) : String?
      or_node.try { |keyword| warn_mixed(call, keyword.naming.article, attribute, selectors) }

      node
    end

    def value_or_warn(call : Declarations::Value, attribute : String, selectors : Selectors::SelectorChecker) : Nil
      return unless or_node

      warn_mixed(call, shown_item, attribute, selectors)
    end

    def warn_mixed(
      call : Declarations::Value,
      shown : String,
      attribute : String,
      selectors : Selectors::SelectorChecker,
    ) : Nil
      read = call.syntax.args.first? || call.syntax

      selectors.warn(Attributes::MixedTypeError.new(read.position, read.text, shown, attribute))
    end

    def any_node : String?
      node || or_node
    end

    def json? : Bool
      shape.value? && only_values? && values.try(&.all?(&.json?)) || false
    end

    def item : Given
      copy_with(shape: GivenShape::Value, several: false)
    end

    def reaches_nodes? : Bool
      !any_node.nil? || either
    end

    def only_values? : Bool
      any_node.nil? && !either
    end

    def shown : String
      node.try { |keyword| return keyword.naming.article }
      return "a node or a value" unless values

      shown_values
    end

    def shown_item : String
      values.try(&.first?).try(&.shown) || VALUE
    end

    def shown_values : String
      case shape
      in .list?  then "a list"
      in .hash?  then "a hash"
      in .entry? then ENTRY
      in .value? then shown_item
      end
    end

    def shown_misfit(collection : Attributes::Collection, types : Array(Attributes::DataType)) : String?
      return nil if either

      case shape
      in .hash?  then return "a hash" if collection.single?
      in .list?  then return "a list" if collection.hash? || (several && collection.single?)
      in .entry? then nil
      in .value?
        return values.try(&.first?).try(&.shown) if collection.hash?
      end

      values.try(&.find { |type| !Given.takes?(types, type) }).try(&.shown)
    end

    def shown_misfit_item(held : Array(String), taken : Array(Attributes::DataType)) : String?
      if keyword = node
        return nil if keyword == NODE || held.includes?(keyword)

        return keyword.naming.shown_node
      end
      return shown_item if taken.empty? && only_values?
      return nil if taken.empty?

      misfit_value(taken).try(&.shown)
    end

    def shown_misfit_values(taken : Array(Attributes::DataType), names : Bool = true) : String?
      node.try { |keyword| return keyword.naming.article }

      misfit_value(taken, names).try(&.shown)
    end

    def mixed_value(taken : Array(Attributes::DataType)) : String?
      return nil if taken.empty? || !only_values?

      given = Attributes::DataType.flat(values.not_nil!)
      return nil unless given.any? { |type| Given.takes?(taken, type) }

      flat = Attributes::DataType.flat(taken)
      given.each do |type|
        return type.shown_listed unless Given.takes?(taken, type)

        listed = type.as?(Attributes::EnumType) || next
        next if flat.any?(Attributes::StringType)

        lacked = listed.names.find { |name| flat.none? { |each| each.as?(Attributes::EnumType).try(&.lists?(name)) } }
        return lacked if lacked
      end
      nil
    end

    def misfit_value(taken : Array(Attributes::DataType), names : Bool = true) : Attributes::DataType?
      values.try(&.find { |type| !Given.takes?(taken, type, names) }) if only_values?
    end

    def self.takes?(types : Array(Attributes::DataType), type : Attributes::DataType, names : Bool = true) : Bool
      return true if types.empty?

      taken = Attributes::DataType.flat(types)
      Attributes::DataType.flat([type]).any? { |given| taken.any?(&.takes_type?(given, names)) }
    end
  end
end
