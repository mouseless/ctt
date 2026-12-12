module Ctt::Imports::JsonSchema
  class BlockReader < SchemaReader
    KNOWN_TYPES = Schemas::Schema::TYPE_PRIMITIVES + [
      Schemas::Schema::TYPE_NULL, Schemas::Schema::TYPE_LIST, Schemas::Schema::TYPE_HASH,
    ]

    @column = 0
    @names : Set(String)
    @families : Set(String)
    @defs : Hash(String, JSON::Any)

    def initialize(@json : JSON::Any, @file : String)
      @defs = JsonSchema.defs(json)
      @names = @defs.keys.reject(&.starts_with?('$')).to_set
      @families = @names.select { |name| @defs[name][KEY_ONE_OF]? }.to_set
    end

    def read : Syntax::SchemaBlock
      read_block
    rescue error : ArgumentError
      raise Diagnostics::TreeError.new(@file, error.message.to_s)
    end

    private def read_block : Syntax::SchemaBlock
      JsonSchema.external(@json).try { |ref| @errors << Schemas::UnbuiltRefError.new(@file, ref) }
      attributes = attributes(Schemas::Schema::ROOT_NAME, @json)
      node_types = @names.map { |name| node_type(name) }

      Syntax::SchemaBlock.new(attributes, node_types)
    end

    private def node_type(name : String) : Syntax::SchemaNodeType
      at = place
      json = @defs[name]
      if json[KEY_ONE_OF]?
        @errors << Schemas::UnbuiltTypeError.new(at, "#{name.naming.kebab}: #{KEY_ONE_OF}")
      end

      block = Syntax::SchemaBlock.new(attributes(name, json), [] of Syntax::SchemaNodeType)
      Syntax::SchemaNodeType.new(name.naming.kebab, at, block, key: name)
    end

    private def attributes(owner : String, json : JSON::Any) : Array(Syntax::SchemaAttribute)
      required = (json[KEY_REQUIRED]?.try(&.as_a?) || [] of JSON::Any).compact_map(&.as_s?)
      properties = json[KEY_PROPERTIES]?.try(&.as_h?) || {} of String => JSON::Any

      properties.compact_map { |key, property| attribute(owner, key, property, required.includes?(key)) }
    end

    private def attribute(
      owner : String, key : String, property : JSON::Any, required : Bool,
    ) : Syntax::SchemaAttribute?
      at = place
      name = key.naming.kebab
      return refuse(Schemas::PropertyShapeError.new(at, owner.naming.kebab, name)) unless property.as_h?
      if property[KEY_ITEMS]?.try(&.as_a?)
        return refuse(Schemas::UnbuiltTypeError.new(at, "#{key}: items as a list"))
      end
      unbuilt(name, property).try { |type| return refuse(Schemas::UnbuiltTypeError.new(at, type)) }
      return nil unless named?(at, property)

      items = property[KEY_ITEMS]?
      hash = hash_entry(property)
      entry = items || hash
      shape = ShapeReader.new(at, name, @errors, @names, @families)
      type = shape.read(entry || property, !entry.nil?) || return nil

      Syntax::SchemaAttribute.new(
        name, at, type,
        optional: shape.optional? || (!required && !entry),
        list: !items.nil?,
        hash: hash ? at : nil,
        key: key,
        default: property[KEY_DEFAULT]?.try(&.to_value),
        required: required && !shape.optional?,
      )
    end

    private def place : Position
      Position.new(@file, 0, @column += 1)
    end

    private def hash_entry(property : JSON::Any) : JSON::Any?
      return nil unless property[KEY_TYPE]?.try(&.as_s?) == Schemas::Schema::TYPE_HASH

      property[KEY_ANY_KEY]?.try { |entry| entry if entry.as_h? }
    end

    private def unbuilt(name : String, property : JSON::Any) : String?
      entry = property[KEY_ITEMS]? || hash_entry(property)
      own = local_name(property) || entry.try { |item| local_name(item) }
      built_in = [MARK_DEF, REF_DEF, REL_DEF, NODE_DEF, ANY_DEF]
      return own if own && own.starts_with?('$') && !built_in.includes?("#{REF_LOCAL}#{own}")

      "#{name}: #{KEY_ANY_KEY}" if property[KEY_ANY_KEY]? && !hash_entry(property)
    end

    private def named?(at : Position, property : JSON::Any) : Bool
      found = @errors.size
      entry = property[KEY_ITEMS]? || hash_entry(property)
      [property, entry].compact.each do |shape|
        (JsonSchema.types(shape[KEY_TYPE]?) || [] of String).each do |type|
          next if KNOWN_TYPES.includes?(type)

          @errors << Schemas::UnknownFileTypeError.new(at, type, KNOWN_TYPES)
        end
      end

      @errors.size == found
    end

    private def local_name(json : JSON::Any) : String?
      json[KEY_REF]?.try(&.as_s?)
        .try(&.lchop(REF_LOCAL).gsub("/#{KEY_DEFS}/", Schemas::Schema::NAME_NESTED))
    end

    private def refuse(error : Error) : Nil
      @errors << error

      nil
    end
  end
end
