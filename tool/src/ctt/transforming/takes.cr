module Ctt::Transforming
  module Takes
    SEVERAL_KEYS = "a key call giving several texts"

    def self.check_data(
      declaration : Syntax::Declaration,
      call : Syntax::Value,
      given : Functions::Given,
      node_type : Domain::NodeType,
      field : String,
    ) : Nil
      types = node_type.declared_types(field)
      hash = node_type.hash?(field)
      list = !hash && node_type.collection?(field)
      shown = given.node.try { |keyword| Domain::Naming.article(keyword) } || shown_values(given, hash, list, types)
      return unless shown

      raise EntriesExpectedError.new(call.position, declaration.property, shown) if hash

      raise TypeMismatchError.new(call.position, declaration.property, types, shown)
    end

    private def self.shown_values(given : Functions::Given, hash : Bool, list : Bool, types : Array(String)) : String?
      return nil if given.either

      case given.shape
      in .hash?  then return "a hash" unless hash || list
      in .list?  then return "a list" if hash || (given.several && !list)
      in .entry? then nil
      in .value? then return given.values.try(&.first?).try { |type| Domain::Naming.article(type) } if hash
      end

      given.values.try(&.find { |type| !takes?(types, type) }).try { |type| Domain::Naming.article(type) }
    end

    private def self.takes?(types : Array(String), type : String) : Bool
      return true if types.empty? || types.includes?(type)

      numbers = {Domain::Schema::TYPE_NUMBER, Domain::Schema::TYPE_INTEGER}
      numbers.includes?(type) && types.any? { |taken| numbers.includes?(taken) }
    end

    def self.check_ref(
      declaration : Syntax::Declaration,
      call : Syntax::Value,
      given : Functions::Given,
      pointed : String,
    ) : Nil
      return unless given.values

      raise TypeMismatchError.new(call.position, declaration.property, [pointed], given.shown_item)
    end

    def self.check_child_nodes(
      declaration : Syntax::Declaration,
      call : Syntax::Value,
      child : Domain::NodeType,
      given : Functions::Given?,
    ) : Nil
      if given.nil? || given.reaches_nodes?
        raise FillOutsideMapError.new(call.position, declaration.property, call.text)
      end
      raise Diagnostics::NotSupportedError.new(call.position, SEVERAL_KEYS) if given.shape.list?
    end

    def self.check_items(
      declaration : Syntax::Declaration,
      call : Syntax::Value,
      given : Functions::Given,
      items : Array(String),
      nodes : Bool,
    ) : Nil
      shown = nodes ? shown_node_items(given, items) : shown_value_items(given, items)
      return unless shown

      raise TypeMismatchError.new(call.position, declaration.property, items, shown)
    end

    private def self.shown_node_items(given : Functions::Given, items : Array(String)) : String?
      return given.shown_item if given.only_values?

      keyword = given.node
      return nil if keyword.nil? || keyword == Functions::Given::NODE || items.includes?(keyword)

      Domain::Naming.article(keyword)
    end

    private def self.shown_value_items(given : Functions::Given, items : Array(String)) : String?
      given.node.try { |keyword| return Domain::Naming.article(keyword) }

      given.values.try(&.find { |type| !takes?(items, type) }).try { |type| Domain::Naming.article(type) }
    end

    def self.data(
      result : Functions::Result,
      declaration : Syntax::Declaration,
      node : Domain::Node,
      field : String,
    ) : Error?
      if found = result.nodes.first?
        shown = Domain::Naming.article(found.node_type.keyword)
        types = node.node_type.declared_types(field)

        return TypeMismatchError.new(declaration.value.position, declaration.property, types, shown)
      end
      return nil unless declaration.value.kind.call?

      result.value.try { |value| data_value(value, declaration, node, field) }
    end

    private def self.data_value(
      value : JSON::Any,
      declaration : Syntax::Declaration,
      node : Domain::Node,
      field : String,
    ) : Error?
      position = declaration.value.position
      return nil if value.raw.nil?
      if node.node_type.hash?(field)
        pairs = value.as_h? || return EntriesExpectedError.new(position, declaration.property, shown(value))
        pairs.each_value { |held| data_item(held, position, declaration, node, field).try { |error| return error } }

        return nil
      end
      return nil if value.as_h?

      data_item(value, position, declaration, node, field)
    end

    def self.data_item(
      value : JSON::Any,
      position : Position,
      declaration : Syntax::Declaration,
      node : Domain::Node,
      field : String,
    ) : Error?
      types = node.node_type.declared_types(field)
      items = value.as_a? || [value]
      foreign = items.find do |item|
        type = Domain::Schema.primitive_type(item)
        type.nil? || !Domain::Schema.takes?(types, type)
      end
      return nil if foreign.nil? || foreign.as_h? || types.empty?

      shown = broken?(types, foreign) ? foreign.to_json : shown(foreign)
      TypeMismatchError.new(position, declaration.property, types, shown)
    end

    private def self.broken?(types : Array(String), item : JSON::Any) : Bool
      return false if types.includes?(Domain::Schema::TYPE_NUMBER) || !types.includes?(Domain::Schema::TYPE_INTEGER)

      raw = item.raw
      raw.is_a?(Float64) && raw != raw.trunc
    end

    def self.ref(result : Functions::Result, call : Syntax::Value, name : String, pointed : String) : Error?
      found = result.value.try(&.as_a?).try(&.first?) || return nil

      TypeMismatchError.new(call.position, name, [pointed], shown(found))
    end

    def self.shown(value : JSON::Any) : String
      case value.raw
      when String         then Domain::Naming.article(Domain::Schema::TYPE_STRING)
      when Int64, Float64 then Domain::Naming.article(Domain::Schema::TYPE_NUMBER)
      when Bool           then Domain::Naming.article(Domain::Schema::TYPE_BOOLEAN)
      else                     Functions::Given::VALUE
      end
    end
  end
end
