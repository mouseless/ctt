module Ctt::Schemas
  class DefReader
    KNOWN_TYPES = Schema::TYPE_PRIMITIVES + [Schema::TYPE_NULL, Schema::TYPE_LIST, Schema::TYPE_HASH]

    @attributes = {} of String => Attributes::Attribute
    @id_types : Array(String)? = nil

    def initialize(
      @name : String,
      @json : JSON::Any,
      @names : Set(String),
      @families : Set(String),
      @file : String,
      @errors : Array(Error),
      @id : String,
      @tree : Trees::TreeName,
    )
    end

    def read : NodeType
      refuse_family
      properties.each do |attribute_key, property|
        unless property.as_h?
          next @errors << PropertyShapeError.new(@file, @name.naming.kebab, attribute_key.naming.kebab)
        end
        if property[Schema::KEY_ITEMS]?.try(&.as_a?)
          next @errors << UnbuiltTypeError.new(@file, "#{attribute_key}: items as a list")
        end

        read(attribute_key, property).try { |attribute| @attributes[attribute_key] = attribute }
      end

      required.each do |attribute_key, at|
        @attributes[attribute_key]?.try { |found| @attributes[attribute_key] = found.copy_with(required: at) }
      end

      @attributes.transform_values! do |found|
        found.collection.single? && !found.required? ? found.copy_with(optional: true) : found
      end
      check_id

      NodeType.new(@name, @id, @attributes)
    end

    private def read(attribute_key : String, property : JSON::Any) : Attributes::Attribute?
      return nil if source_only?(attribute_key, property)

      typed = types(property[Schema::KEY_TYPE]?)
      union = FileUnion.new(@file, attribute_key.naming.kebab, @errors, @names, @families)
      shaped = union.read(property)
      id_types = shaped.try { |type| [type.name] } || typed
      @id_types = id_types if id_types && attribute_key.naming.same?(@id) && @id_types.nil?
      json = json?(property)
      attribute = Attributes::Attribute.new(
        attribute_key,
        data_type: json ? Attributes::JsonType.new : shaped || Attributes::DataType.first(typed),
        optional: !json && (union.optional? || typed.try(&.includes?(Schema::TYPE_NULL))) || false,
        default: property[Schema::KEY_DEFAULT]?.try(&.to_value),
        declared: @file,
      )
      attribute = mark(attribute, property)
      unbuilt(attribute_key, property).try { |type| @errors << UnbuiltTypeError.new(@file, type) }
      check_named(property)
      attribute = reference(attribute, property)

      item = entry(property)
      child = item.try { |found| node_type_name(found) }
      single = node_type_name(property)
      items = item.try { |found| types(found[Schema::KEY_TYPE]?) }
      json_items = item.try { |found| json?(found) } || false
      item_union = FileUnion.new(@file, attribute_key.naming.kebab, @errors, @names, @families)
      item_shaped = item.try { |found| item_union.read(found) }
      listed = !items.nil? || json_items || !item_shaped.nil? || item.try { |found| mark_def?(found) } || false
      listed ||= attribute.attribute_type.ref? && !ref?(property)
      default = attribute.default || empty_collection(property, child, listed)

      collection = if hash_entry(property)
                     Attributes::Collection::Hash
                   elsif listed || child
                     Attributes::Collection::List
                   else
                     Attributes::Collection::Single
                   end
      data_type = if json_items
                    Attributes::JsonType.new
                  else
                    item_shaped || Attributes::DataType.first(items) || attribute.data_type
                  end
      attribute = attribute.copy_with(data_type: data_type, default: default, collection: collection)
      held = single || child
      return held_union(attribute, item ? item_union : union) unless held && !attribute.attribute_type.ref?

      attribute.copy_with(attribute_type: Attributes::AttributeType::NodeType, node_types: [held])
    end

    private def held_union(attribute : Attributes::Attribute, union : FileUnion) : Attributes::Attribute
      marked = attribute.copy_with(attribute_type: Attributes::AttributeType::Mark) unless union.marks.empty?
      return marked || attribute if union.node_types.empty?

      kind = attribute.union.try(&.kind.attribute_type) || Attributes::AttributeType::NodeType
      attribute.copy_with(attribute_type: kind, node_types: union.node_types)
    end

    private def node_type_name(json : JSON::Any) : String?
      local_name(json).try { |name| name if @names.includes?(name) }
    end

    private def empty_collection(property : JSON::Any, child : String?, listed : Bool) : Trees::Value?
      return unless child || listed

      kept_as_list = child || !hash_entry(property)
      Trees::Value.new(kept_as_list ? [] of Trees::Value : {} of String => Trees::Value)
    end

    private def refuse_family : Nil
      return unless @json[Schema::KEY_ONE_OF]?

      @errors << UnbuiltTypeError.new(@file, "#{@name.naming.kebab}: #{Schema::KEY_ONE_OF}")
    end

    private def types(type : JSON::Any?) : Array(String)?
      JsonShape.types(type)
    end

    private def required : Hash(String, Position | String)
      listed = @json[Schema::KEY_REQUIRED]?.try(&.as_a?) || [] of JSON::Any
      keys = listed.compact_map(&.as_s?).reject do |attribute_key|
        @attributes[attribute_key]?.try(&.optional)
      end

      keys.to_h { |attribute_key| {attribute_key, @file.as(Position | String)} }
    end

    private def check_id : Nil
      types = @id_types || return
      return unless (types - [Schema::TYPE_NULL, Schema::TYPE_ID]).any?

      @errors << IdTypeError.new(
        @file,
        @name.naming.kebab,
        @id,
      )
    end

    private def entry(property : JSON::Any) : JSON::Any?
      property[Schema::KEY_ITEMS]? || hash_entry(property)
    end

    private def hash_entry(property : JSON::Any) : JSON::Any?
      return nil unless property[Schema::KEY_TYPE]?.try(&.as_s?) == Schema::TYPE_HASH

      property[Schema::KEY_ANY_KEY]?.try { |entry| entry if entry.as_h? }
    end

    private def mark(attribute : Attributes::Attribute, property : JSON::Any) : Attributes::Attribute
      name = attribute.key.naming.kebab
      if property[Schema::KEY_REF]?.try(&.as_s?) == Schema::MARK_DEF
        attribute = attribute.copy_with(attribute_type: Attributes::AttributeType::Mark)
        if type = property[Schema::KEY_TYPE]?
          return attribute if json?(property)

          primitive = Schema::TYPE_PRIMITIVES + [Schema::TYPE_NULL]
          wrong = (types(type) || [] of String).find { |found| !primitive.includes?(found) }
          wrong.try { |found| @errors << MarkOfNodeError.new(@file, name, found) }

          return attribute
        end
        return attribute if property[Schema::KEY_ENUM]?

        if default = property[Schema::KEY_DEFAULT]?
          data_type = literal_type(default).try { |type| Attributes::DataType.named(type) }

          return data_type ? attribute.copy_with(data_type: data_type) : attribute
        end

        attribute = attribute.copy_with(data_type: Attributes::BooleanType.new, default: Trees::Value.new(true))
      end

      item = entry(property) || return attribute
      return attribute unless item[Schema::KEY_REF]?.try(&.as_s?) == Schema::MARK_DEF

      attribute = attribute.copy_with(attribute_type: Attributes::AttributeType::Mark)
      return attribute if item[Schema::KEY_TYPE]? || item[Schema::KEY_ENUM]?

      type = item[Schema::KEY_DEFAULT]?.try { |default| literal_type(default) } || Schema::MARK_TYPE
      attribute.copy_with(data_type: Attributes::DataType.named(type))
    end

    private def reference(attribute : Attributes::Attribute, property : JSON::Any) : Attributes::Attribute
      if entry = hash_entry(property).try { |found| found if ref?(found) }
        @errors << RefHashError.new(@file, attribute.key.naming.kebab, rel?(entry))

        return attribute
      end

      item = property[Schema::KEY_ITEMS]?
      ref = ref?(property) ? property : (item if item && ref?(item))
      return attribute unless ref

      node_type = ref[Schema::REF_NODE_TYPE]?.try(&.as_s?)
      unless node_type
        any_node = rel?(ref) ? Schema::REL_NODE : Schema::REF_NODE
        @errors << UnbuiltTypeError.new(@file, "#{attribute.key.naming.kebab}: #{any_node}")

        return attribute
      end

      unless @names.includes?(node_type)
        names = @names.map { |name| name.naming.kebab }
        @errors << UnknownRefNodeTypeError.new(@file, node_type.naming.kebab, names)

        return attribute
      end

      data_type = attribute.data_type
      data_type = Attributes::StringType.new if data_type.nil? || ref != property

      attribute.copy_with(
        attribute_type: Attributes::AttributeType::Ref,
        node_types: [node_type],
        data_type: data_type,
        relation: relation(ref),
      )
    end

    private def relation(ref : JSON::Any) : Attributes::Relation?
      return nil unless rel?(ref)

      opposite = ref[Schema::REL_OPPOSITE]?.try(&.as_a?) || [] of JSON::Any

      Attributes::Relation.new(
        ref[Schema::REL_ROLE]?.try(&.as_s?).try(&.naming.kebab),
        opposite[0]?.try(&.as_s?).try(&.naming.kebab),
        opposite[1]?.try(&.as_s?).try(&.naming.kebab),
        @file,
      )
    end

    private def source_only?(attribute_key : String, property : JSON::Any) : Bool
      kind = held_kind(property) || return false
      return false if @tree.holds?(kind)

      relation = rel?(property) || entry(property).try { |item| rel?(item) } || false
      @errors << SourceOnlyAttributeError.new(@file, attribute_key.naming.kebab, kind, relation)

      true
    end

    private def held_kind(property : JSON::Any) : Attributes::AttributeType?
      item = entry(property)
      return Attributes::AttributeType::Mark if marked?(property) || item.try { |found| marked?(found) }

      Attributes::AttributeType::Ref if ref?(property) || item.try { |found| ref?(found) }
    end

    private def mark_def?(json : JSON::Any) : Bool
      JsonShape.mark_def?(json)
    end

    private def marked?(json : JSON::Any) : Bool
      mark_def?(json) || json[Schema::KEY_ANY_OF]?.try(&.as_a?).try(&.any? { |member| mark_def?(member) }) || false
    end

    private def ref?(json : JSON::Any) : Bool
      json[Schema::KEY_REF]?.try(&.as_s?) == Schema::REF_DEF || rel?(json)
    end

    private def rel?(json : JSON::Any) : Bool
      json[Schema::KEY_REF]?.try(&.as_s?) == Schema::REL_DEF
    end

    private def literal_type(value : JSON::Any) : String?
      case value.raw
      when Bool       then Schema::TYPE_BOOLEAN
      when String     then Schema::TYPE_STRING
      when Int, Float then Schema::TYPE_NUMBER
      end
    end

    private def unbuilt(attribute_key : String, property : JSON::Any) : String?
      own = local_name(property) || entry(property).try { |item| local_name(item) }
      built_in = [Schema::MARK_DEF, Schema::REF_DEF, Schema::REL_DEF]
      return own if own && own.starts_with?('$') && !built_in.includes?("#{Schema::REF_LOCAL}#{own}")

      "#{attribute_key.naming.kebab}: #{Schema::KEY_ANY_KEY}" if property[Schema::KEY_ANY_KEY]? && !hash_entry(property)
    end

    private def json?(shape : JSON::Any) : Bool
      JsonShape.json?(shape)
    end

    private def check_named(property : JSON::Any) : Nil
      [property, entry(property)].compact.each do |shape|
        (types(shape[Schema::KEY_TYPE]?) || [] of String).each do |type|
          next if KNOWN_TYPES.includes?(type)

          @errors << UnknownFileTypeError.new(@file, type, KNOWN_TYPES)
        end

        ref = shape[Schema::KEY_REF]?.try(&.as_s?) || next
        name = local_name(shape) || next
        next if !ref.starts_with?(Schema::REF_LOCAL) || name.starts_with?('$') || @names.includes?(name)

        @errors << UnknownRefNodeTypeError.new(@file, name.naming.kebab, @names.map(&.naming.kebab))
      end
    end

    private def properties : Hash(String, JSON::Any)
      @json[Schema::KEY_PROPERTIES]?.try(&.as_h?) || {} of String => JSON::Any
    end

    private def local_name(json : JSON::Any) : String?
      json[Schema::KEY_REF]?.try(&.as_s?)
        .try(&.lchop(Schema::REF_LOCAL).gsub("/#{Schema::KEY_DEFS}/", Schema::NAME_NESTED))
    end
  end
end
