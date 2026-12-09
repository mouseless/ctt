module Ctt::Functions
  class AttachedSources
    def self.held(given : Given?) : Given?
      given = given || return nil
      return nil if given.either

      node, values = given.node, given.values
      if given.shape.entry? || given.shape.hash?
        return Given.values(values, GivenShape::Entry) if values && node.nil?

        return nil
      end

      return Given.nodes(node) if node && values.nil?

      Given.values(values) if values && node.nil?
    end

    @by_attribute = {} of {String, String} => Given?
    @by_node_type = {} of String => Given?

    def attach(
      owner : Schemas::NodeType,
      attribute : Attributes::Attribute,
      given : Given?,
      schema : Schemas::Schema,
    ) : Nil
      held = AttachedSources.held(given)
      merge(@by_attribute, {owner.keyword, attribute.key}, held)
      schema.node_types(attribute).each do |built|
        merge(@by_node_type, built.keyword, held.try(&.node).try { |keyword| Given.nodes(keyword) })
      end
    end

    def of_attribute(owner : String, attribute : String) : Given?
      @by_attribute[{owner, attribute}]?
    end

    def of_node_type(keyword : String) : Given?
      @by_node_type[keyword]?
    end

    private def merge(table : Hash(K, Given?), key : K, given : Given?) : Nil forall K
      return table[key] = given unless table.has_key?(key)

      table[key] = nil unless table[key] == given
    end
  end
end
