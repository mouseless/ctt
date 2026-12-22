module Ctt::Imports::JsonSchema
  class SchemaWriter
    def initialize(@schema : Schemas::Schema)
    end

    def json : JSON::Any
      written = node_type(@schema.declared_root)
      defs = Shape.new
      held = @schema.declared_types.to_h { |node_type| {node_type.name, node_type(node_type)} }
      held.each { |name, shape| defs_of(held[outer(name)]?, defs)[last(name)] = JSON::Any.new(shape) }
      @schema.families.each { |keyword, members| defs[keyword.naming.pascal] = JSON::Any.new(family(members)) }
      written[KEY_DEFS] = JSON::Any.new(defs) unless defs.empty?

      JSON::Any.new(written)
    end

    private def node_type(node_type : Schemas::NodeType) : Shape
      attributes = node_type.attributes.values
      written = Shape.new
      required = attributes.select(&.required?).map { |attribute| JSON::Any.new(attribute.key) }
      written[KEY_REQUIRED] = JSON::Any.new(required) unless required.empty?
      properties = attributes.to_h { |attribute| {attribute.key, JSON::Any.new(attribute.schema_json)} }
      written[KEY_PROPERTIES] = JSON::Any.new(properties) unless properties.empty?

      written
    end

    private def family(members : Array(String)) : Shape
      ShapeWriter.one_of(members.map { |member| member_name(member) })
    end

    private def member_name(keyword : String) : String
      return keyword.naming.pascal if @schema.family?(keyword)

      @schema.node_type(keyword).try(&.name) || keyword.naming.pascal
    end

    private def defs_of(holder : Shape?, top : Shape) : Shape
      holder = holder || return top

      (holder[KEY_DEFS] ||= JSON::Any.new(Shape.new)).as_h
    end

    private def outer(name : String) : String
      name.rpartition(Schemas::Schema::NAME_NESTED).first
    end

    private def last(name : String) : String
      name.rpartition(Schemas::Schema::NAME_NESTED).last
    end
  end
end
