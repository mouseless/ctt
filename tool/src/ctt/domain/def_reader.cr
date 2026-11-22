module Ctt::Domain
  # One `$def` of a schema file read into a node type, keeping every error
  # the language finds in it.
  class DefReader
    @children = [] of {String, String}
    @nodes = {} of String => String
    @references = {} of String => String
    @defaults = {} of String => JSON::Any
    @types = {} of String => Array(String)
    @items = {} of String => Array(String)
    @hashes = [] of String
    @marks = [] of String

    # `names`: the schema's node types.
    def initialize(
      @name : String,
      @json : JSON::Any,
      @names : Set(String),
      @file : String,
      @errors : Array(Error),
      @id : String,
    )
    end

    def read : NodeType
      refuse_family
      properties.each { |field, property| read(field, property) }
      check_id

      NodeType.new(
        @name, @children, @references, @defaults, @id, properties.keys, @types, required,
        marks: @marks, nodes: @nodes, items: @items, hashes: @hashes,
      )
    end

    private def read(field : String, property : JSON::Any) : Nil
      property[Schema::DEFAULT]?.try { |value| @defaults[field] = value }
      types(property[Schema::TYPE]?).try { |types| @types[field] = types }
      mark(field, property)
      unbuilt(field, property).try { |type| @errors << UnbuiltTypeError.new(@file, type) }
      reference(field, property)

      target = entry(property).try { |item| local_name(item) }
      @children << {field, target} if target && @names.includes?(target)
      entry(property).try { |item| types(item[Schema::TYPE]?) }.try { |types| @items[field] = types }
      # A collection's default is always empty, of values or of child
      # nodes: `[]`, or `{}` for a hash of values, while a hash of child
      # nodes is a list until it's exported.
      @defaults[field] = JSON::Any.new([] of JSON::Any) if @items.has_key?(field) || target
      @hashes << field if hash_entry(property)
      @defaults[field] = JSON::Any.new({} of String => JSON::Any) if hash_entry(property) && !target
      local_name(property).try { |single| @nodes[field] = single if @names.includes?(single) }
    end

    # A family, a `$def` holding a `oneOf` of its members' `$ref`s, comes
    # later.
    private def refuse_family : Nil
      return unless @json[Schema::ONE_OF]?

      @errors << UnbuiltTypeError.new(@file, "#{Naming.kebab(@name)}: #{Schema::ONE_OF}")
    end

    private def types(type : JSON::Any?) : Array(String)?
      type = type || return nil

      type.as_a?.try(&.compact_map(&.as_s?)) || type.as_s?.try { |single| [single] }
    end

    # A `null` among a property's types makes it optional, as `?` does.
    private def required : Hash(String, Position | String)
      listed = @json[Schema::REQUIRED]?.try(&.as_a?) || [] of JSON::Any
      fields = listed.compact_map(&.as_s?).reject { |field| @types[field]?.try(&.includes?(Schema::NULL_TYPE)) }

      fields.to_h { |field| {field, @file.as(Position | String)} }
    end

    private def check_id : Nil
      id_field = @types.keys.find { |field| Naming.same?(field, @id) } || return
      return unless (@types[id_field] - [Schema::NULL_TYPE, Schema::ID_TYPE]).any?

      @errors << IdTypeError.new(@file, @name == Schema::ROOT ? Schema::ROOT_SHOWN : Naming.kebab(@name), @id)
    end

    # What a collection holds: a list's `items`, or a hash's
    # `additionalProperties`, `{ "type": "object", "additionalProperties":
    # { "type": "string" } }`.
    private def entry(property : JSON::Any) : JSON::Any?
      property[Schema::ITEMS]? || hash_entry(property)
    end

    private def hash_entry(property : JSON::Any) : JSON::Any?
      return nil unless property[Schema::TYPE]?.try(&.as_s?) == Schema::HASH_TYPE

      property[Schema::ANY_KEY]?.try { |entry| entry if entry.as_h? }
    end

    # `{ "$ref": "#/$defs/$Mark" }`: a mark, `mark(true)` without a type or
    # a default, and with a default alone the default's type, as a block's
    # literal; an array of them, a list of marks, which takes a type and no
    # default.
    private def mark(field : String, property : JSON::Any) : Nil
      if property[Schema::REF]?.try(&.as_s?) == Schema::MARK
        @marks << field
        return if property[Schema::TYPE]?

        if default = property[Schema::DEFAULT]?
          literal_type(default).try { |type| @types[field] = [type] }

          return
        end

        @types[field] = [Schema::MARK_TYPE]
        @defaults[field] = JSON::Any.new(true)
      end

      item = entry(property) || return
      return unless item[Schema::REF]?.try(&.as_s?) == Schema::MARK

      @marks << field
      return unless item[Schema::DEFAULT]? || !item[Schema::TYPE]?

      @errors << UntypedMarksError.new(@file, Naming.kebab(field), hash_entry(property) ? "hash" : "list")
    end

    # `{ "$ref": "#/$defs/$Ref", "$type": "Class" }`: a ref to a node of a
    # type the schema has, holding its ref ID, a string; as `items`, a list
    # of them, and never a hash, as a list is keyed by ref ID already.
    private def reference(field : String, property : JSON::Any) : Nil
      if hash_entry(property).try { |entry| ref?(entry) }
        return @errors << RefHashError.new(@file, Naming.kebab(field))
      end

      item = property[Schema::ITEMS]?
      ref = ref?(property) ? property : (item if item && ref?(item))
      return unless ref

      node_type = ref[Schema::REF_NODE_TYPE]?.try(&.as_s?) || ""
      unless @names.includes?(node_type)
        names = @names.map { |name| Naming.kebab(name) }

        return @errors << UnknownRefNodeTypeError.new(@file, Naming.kebab(node_type), names)
      end

      @references[field] = node_type
      ref == property ? (@types[field] ||= [Schema::REF_TYPE]) : (@items[field] ||= [Schema::REF_TYPE])
    end

    private def ref?(json : JSON::Any) : Bool
      json[Schema::REF]?.try(&.as_s?) == Schema::REF_DEF
    end

    private def literal_type(value : JSON::Any) : String?
      case value.raw
      when Bool       then Schema::BOOLEAN_TYPE
      when String     then Schema::STRING_TYPE
      when Int, Float then Schema::NUMBER_TYPE
      end
    end

    # What a property declares that isn't built yet: a `$` type but `$Mark`
    # and `$Ref`, `json` written as `{}`, an enum, a union, or `any` as a
    # name.
    private def unbuilt(field : String, property : JSON::Any) : String?
      own = local_name(property) || entry(property).try { |item| local_name(item) }
      return own if own && own.starts_with?('$') && ![Schema::MARK, Schema::REF_DEF].includes?("#{Schema::LOCAL}#{own}")

      name = Naming.kebab(field)
      return "#{name}: {}" if property.as_h?.try(&.empty?)
      return "#{name}: #{Schema::ENUM}" if property[Schema::ENUM]?
      return "#{name}: #{Schema::ANY_OF}" if property[Schema::ANY_OF]?
      return "#{name}: #{Schema::ANY_KEY}" if property[Schema::ANY_KEY]? && !hash_entry(property)

      types = property[Schema::TYPE]?.try(&.as_a?).try { |list| list.compact_map(&.as_s?) - [Schema::NULL_TYPE] }
      "#{name}: #{types.join(" | ")}" if types && types.size > 1
    end

    private def properties : Hash(String, JSON::Any)
      @json[Schema::PROPERTIES]?.try(&.as_h?) || {} of String => JSON::Any
    end

    # The `$def` a local `$ref` names; every `$ref` is local by now.
    private def local_name(json : JSON::Any) : String?
      json[Schema::REF]?.try(&.as_s?).try(&.lchop(Schema::LOCAL).gsub("/#{Schema::DEFS}/", Schema::NESTED))
    end
  end
end
