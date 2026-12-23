module Ctt::Attributes
  abstract struct CollectionShape
    abstract def schema_json(item : Imports::JsonSchema::Shape) : Imports::JsonSchema::Shape
  end

  struct ArrayShape
    def schema_json(item : Imports::JsonSchema::Shape) : Imports::JsonSchema::Shape
      Imports::JsonSchema::ShapeWriter.list(item)
    end
  end

  struct HashShape
    def schema_json(item : Imports::JsonSchema::Shape) : Imports::JsonSchema::Shape
      Imports::JsonSchema::ShapeWriter.keyed(item)
    end
  end

  struct PlusShape
    def schema_json(item : Imports::JsonSchema::Shape) : Imports::JsonSchema::Shape
      Imports::JsonSchema::ShapeWriter.plus(item)
    end
  end

  abstract struct DataType
    def schema_json : Imports::JsonSchema::Shape
      Imports::JsonSchema::ShapeWriter.typed(name)
    end

    def mark_json : Imports::JsonSchema::Shape
      Imports::JsonSchema::ShapeWriter.marked(schema_json)
    end

    def primitive_name : String?
      name
    end
  end

  struct JsonType
    def schema_json : Imports::JsonSchema::Shape
      Imports::JsonSchema::ShapeWriter.json_typed
    end

    def primitive_name : String?
    end
  end

  struct EnumType
    def schema_json : Imports::JsonSchema::Shape
      Imports::JsonSchema::ShapeWriter.enumerated(names)
    end

    def primitive_name : String?
    end
  end

  struct UnionType
    def schema_json : Imports::JsonSchema::Shape
      return Imports::JsonSchema::ShapeWriter.any if any?

      names = members.map { |member| member.primitive_name || return members_json }
      Imports::JsonSchema::ShapeWriter.typed(names)
    end

    def mark_json : Imports::JsonSchema::Shape
      any? ? Imports::JsonSchema::ShapeWriter.marked_any : schema_json
    end

    def primitive_name : String?
    end

    private def members_json : Imports::JsonSchema::Shape
      Imports::JsonSchema::ShapeWriter.any_of(members.map(&.schema_json))
    end
  end

  abstract struct UnionMember
    abstract def schema_json : Imports::JsonSchema::Shape

    def primitive_name : String?
    end
  end

  struct ValueMember
    def schema_json : Imports::JsonSchema::Shape
      @type.schema_json
    end

    def primitive_name : String?
      @type.primitive_name
    end
  end

  struct MarkMember
    def schema_json : Imports::JsonSchema::Shape
      @type.mark_json
    end
  end

  struct AnyMember
    def schema_json : Imports::JsonSchema::Shape
      Imports::JsonSchema::ShapeWriter.any
    end
  end

  abstract struct NodesMember
    abstract def def_name : String?

    def schema_json : Imports::JsonSchema::Shape
      Imports::JsonSchema::ShapeWriter.node(def_name)
    end
  end

  struct NodeMember
    def def_name : String?
      @name
    end
  end

  struct FamilyMember
    def def_name : String?
      @keyword.naming.pascal
    end
  end

  struct EveryNodeMember
    def def_name : String?
    end
  end

  struct Relation
    def schema_json : Imports::JsonSchema::Shape
      written = Imports::JsonSchema::Shape.new
      role.try { |name| written[Imports::JsonSchema::REL_ROLE] = JSON::Any.new(name.naming.camel) }
      opposites = [opposite, opposite_role].compact.map { |name| JSON::Any.new(name.naming.camel) }
      written[Imports::JsonSchema::REL_OPPOSITE] = JSON::Any.new(opposites) unless opposites.empty?

      written
    end
  end

  class Attribute
    def schema_json : Imports::JsonSchema::Shape
      item = item_json
      written = shape.try(&.schema_json(item)) || item
      held = written_default || return written

      written.merge({Imports::JsonSchema::KEY_DEFAULT => held.json_any})
    end

    private def item_json : Imports::JsonSchema::Shape
      pointing.try { |member| return Imports::JsonSchema::ShapeWriter.pointed(member.def_name, relation) }
      type = data_type || return Imports::JsonSchema::ShapeWriter.node(node_types.first?)
      return type.schema_json unless attribute_type.mark?
      return Imports::JsonSchema::ShapeWriter.marked if literal_mark?

      type.mark_json
    end

    private def written_default : Trees::Value?
      held = default || return nil
      return nil if held == empty_collection && !required?
      return nil if literal_mark? && held == Parsing::SchemaBlockParser::MARK_DEFAULT

      held
    end

    private def literal_mark? : Bool
      held = default || return false
      return false unless attribute_type.mark? && shape.nil?

      data_type.try(&.name) == Imports::JsonSchema.literal_type(held.json_any)
    end
  end
end
