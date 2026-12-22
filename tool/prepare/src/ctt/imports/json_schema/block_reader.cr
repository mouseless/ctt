module Ctt::Imports::JsonSchema
  class BlockReader < SchemaReader
    KNOWN_TYPES = Schemas::Schema::TYPE_PRIMITIVES + [
      Schemas::Schema::TYPE_NULL, Schemas::Schema::TYPE_LIST, Schemas::Schema::TYPE_HASH,
    ]

    @column = 0
    @names : Set(String)
    @defs : Hash(String, JSON::Any)

    def initialize(@json : JSON::Any, @text : JsonText)
      @defs = JsonSchema.defs(json)
      @names = @defs.keys.reject(&.starts_with?('$')).to_set
    end

    def read : Syntax::SchemaBlock
      attributes = attributes(Schemas::Schema::ROOT_NAME, @json, [] of JsonPlaces::Step)
      node_types = @names.compact_map { |name| node_type(name) }

      Syntax::SchemaBlock.new(attributes, node_types)
    end

    private def node_type(name : String) : Syntax::SchemaNodeType?
      path = name.split(Schemas::Schema::NAME_NESTED).flat_map { |part| [KEY_DEFS, part] of JsonPlaces::Step }
      at = place(path)
      json = @defs[name]
      return family(name, at, json[KEY_ONE_OF], json.as_h.size) if json[KEY_ONE_OF]?

      block = Syntax::SchemaBlock.new(attributes(name, json, path), [] of Syntax::SchemaNodeType)
      Syntax::SchemaNodeType.new(name.naming.kebab, at, block, key: name)
    end

    private def family(name : String, at : Position, one_of : JSON::Any, keys : Int32) : Syntax::SchemaNodeType?
      shown = name.split(Schemas::Schema::NAME_NESTED).last.naming.kebab
      return refuse(Schemas::FamilyBelowTopError.new(at, shown)) if name.includes?(Schemas::Schema::NAME_NESTED)
      return refuse(Schemas::FamilyBesideKeysError.new(at, shown)) if keys > 1

      refs = one_of.as_a?.try(&.map { |member| ref_alone(member) || break })
      return refuse(Schemas::FamilyRefsError.new(at, shown)) unless refs

      members = refs.compact_map { |member| family_member(at, member) }
      block = Syntax::SchemaBlock.new([] of Syntax::SchemaAttribute, members)
      Syntax::SchemaNodeType.new(name.naming.kebab, at, block, key: name, family: true)
    end

    private def ref_alone(member : JSON::Any) : String?
      local_name(member) if member.as_h?.try(&.size) == 1
    end

    private def family_member(at : Position, name : String) : Syntax::SchemaNodeType?
      unless @names.includes?(name)
        return refuse(Schemas::UnknownRefNodeTypeError.new(at, name.naming.kebab, @names.map(&.naming.kebab)))
      end

      empty = Parsing::SchemaBlockParser::EMPTY_BLOCK
      Syntax::SchemaNodeType.new(name.naming.kebab, at, empty, bare: true, key: name)
    end

    private def attributes(
      owner : String, json : JSON::Any, path : Array(JsonPlaces::Step),
    ) : Array(Syntax::SchemaAttribute)
      required = (json[KEY_REQUIRED]?.try(&.as_a?) || [] of JSON::Any).compact_map(&.as_s?)
      properties = json[KEY_PROPERTIES]?.try(&.as_h?) || {} of String => JSON::Any

      properties.compact_map do |key, property|
        attribute(owner, key, property, required.includes?(key), path + [KEY_PROPERTIES, key])
      end
    end

    private def attribute(
      owner : String, key : String, property : JSON::Any, required : Bool, path : Array(JsonPlaces::Step),
    ) : Syntax::SchemaAttribute?
      at = place(path)
      name = key.naming.kebab
      return refuse(Schemas::PropertyShapeError.new(at, owner.naming.kebab, name)) unless property.as_h?
      if property[KEY_ITEMS]?.try(&.as_a?)
        return refuse(Schemas::ItemsTupleError.new(at, name))
      end
      unbuilt(name, property).try { |type| return refuse(Schemas::UnbuiltTypeError.new(at, type)) }
      return nil unless named?(at, property)

      items = property[KEY_ITEMS]?
      hash = hash_entry(property)
      reader = ShapeReader.new(at, name, @errors, @names)
      plus = (reader.plus_items(property) || return nil) if ShapeReader.arrayed?(property)
      entry = items || hash || plus
      shape = collection_shape(items, hash, plus)
      type = reader.read(entry || property, !entry.nil?) || return nil
      asked = shape ? shape.required?(required) : required
      default = property[KEY_DEFAULT]?.try(&.to_value).try { |given| shape ? shape.read(given) : given }

      Syntax::SchemaAttribute.new(
        name, at, type,
        optional: reader.optional? || (!asked && !entry),
        shape: shape,
        marker: (at if shape),
        key: key,
        default: default,
        default_at: (place(path + [KEY_DEFAULT], on_key: false) if default),
        required: asked && !reader.optional?,
      )
    end

    private def collection_shape(
      items : JSON::Any?, hash : JSON::Any?, plus : JSON::Any?,
    ) : Attributes::CollectionShape?
      return Attributes::ArrayShape.new if items
      return Attributes::HashShape.new if hash

      Attributes::PlusShape.new if plus
    end

    private def place(path : Array(JsonPlaces::Step), on_key : Bool = true) : Position
      Position.new(@text.shown, 0, @column += 1, @text.locator(path, on_key))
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
      shapes = [property, entry].compact
      shapes.concat(shapes.flat_map { |shape| shape[KEY_ANY_OF]?.try(&.as_a?) || [] of JSON::Any })
      shapes.each do |shape|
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
