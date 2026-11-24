module Ctt::Domain
  class DefReader
    @children = [] of {String, String}
    @nodes = {} of String => String
    @references = {} of String => String
    @defaults = {} of String => JSON::Any
    @types = {} of String => Array(String)
    @items = {} of String => Array(String)
    @hashes = [] of String
    @marks = [] of String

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
      property[Schema::KEY_DEFAULT]?.try { |value| @defaults[field] = value }
      types(property[Schema::KEY_TYPE]?).try { |types| @types[field] = types }
      mark(field, property)
      unbuilt(field, property).try { |type| @errors << UnbuiltTypeError.new(@file, type) }
      reference(field, property)

      child = entry(property).try { |item| local_name(item) }.try { |name| name if @names.includes?(name) }
      @children << {field, child} if child
      entry(property).try { |item| types(item[Schema::KEY_TYPE]?) }.try { |types| @items[field] = types }
      empty_collection(field, property, child).try { |empty| @defaults[field] ||= empty }
      @hashes << field if hash_entry(property)
      local_name(property).try { |single| @nodes[field] = single if @names.includes?(single) }
    end

    private def empty_collection(field : String, property : JSON::Any, child : String?) : JSON::Any?
      return unless child || @items.has_key?(field)

      kept_as_list = child || !hash_entry(property)
      kept_as_list ? JSON::Any.new([] of JSON::Any) : JSON::Any.new({} of String => JSON::Any)
    end

    private def refuse_family : Nil
      return unless @json[Schema::KEY_ONE_OF]?

      @errors << UnbuiltTypeError.new(@file, "#{Naming.kebab(@name)}: #{Schema::KEY_ONE_OF}")
    end

    private def types(type : JSON::Any?) : Array(String)?
      type = type || return nil

      type.as_a?.try(&.compact_map(&.as_s?)) || type.as_s?.try { |single| [single] }
    end

    private def required : Hash(String, Position | String)
      listed = @json[Schema::KEY_REQUIRED]?.try(&.as_a?) || [] of JSON::Any
      fields = listed.compact_map(&.as_s?).reject { |field| @types[field]?.try(&.includes?(Schema::TYPE_NULL)) }

      fields.to_h { |field| {field, @file.as(Position | String)} }
    end

    private def check_id : Nil
      id_field = @types.keys.find { |field| Naming.same?(field, @id) } || return
      return unless (@types[id_field] - [Schema::TYPE_NULL, Schema::TYPE_ID]).any?

      @errors << IdTypeError.new(@file, @name == Schema::ROOT_NAME ? Schema::ROOT_SHOWN : Naming.kebab(@name), @id)
    end

    private def entry(property : JSON::Any) : JSON::Any?
      property[Schema::KEY_ITEMS]? || hash_entry(property)
    end

    private def hash_entry(property : JSON::Any) : JSON::Any?
      return nil unless property[Schema::KEY_TYPE]?.try(&.as_s?) == Schema::TYPE_HASH

      property[Schema::KEY_ANY_KEY]?.try { |entry| entry if entry.as_h? }
    end

    private def mark(field : String, property : JSON::Any) : Nil
      if property[Schema::KEY_REF]?.try(&.as_s?) == Schema::MARK_DEF
        @marks << field
        if type = property[Schema::KEY_TYPE]?
          primitive = Schema::TYPE_PRIMITIVES + [Schema::TYPE_NULL]
          wrong = (types(type) || [] of String).find { |name| !primitive.includes?(name) }
          wrong.try { |name| @errors << MarkOfNodeError.new(@file, Naming.kebab(field), name) }

          return
        end

        if default = property[Schema::KEY_DEFAULT]?
          literal_type(default).try { |type| @types[field] = [type] }

          return
        end

        @types[field] = [Schema::MARK_TYPE]
        @defaults[field] = JSON::Any.new(true)
      end

      item = entry(property) || return
      return unless item[Schema::KEY_REF]?.try(&.as_s?) == Schema::MARK_DEF

      @marks << field
      return unless item[Schema::KEY_DEFAULT]? || !item[Schema::KEY_TYPE]?

      @errors << UntypedMarksError.new(@file, Naming.kebab(field), hash_entry(property) ? "hash" : "list")
    end

    private def reference(field : String, property : JSON::Any) : Nil
      if hash_entry(property).try { |entry| ref?(entry) }
        return @errors << RefHashError.new(@file, Naming.kebab(field))
      end

      item = property[Schema::KEY_ITEMS]?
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
      json[Schema::KEY_REF]?.try(&.as_s?) == Schema::REF_DEF
    end

    private def literal_type(value : JSON::Any) : String?
      case value.raw
      when Bool       then Schema::TYPE_BOOLEAN
      when String     then Schema::TYPE_STRING
      when Int, Float then Schema::TYPE_NUMBER
      end
    end

    private def unbuilt(field : String, property : JSON::Any) : String?
      own = local_name(property) || entry(property).try { |item| local_name(item) }
      built_in = [Schema::MARK_DEF, Schema::REF_DEF]
      return own if own && own.starts_with?('$') && !built_in.includes?("#{Schema::REF_LOCAL}#{own}")

      name = Naming.kebab(field)
      return "#{name}: {}" if property.as_h?.try(&.empty?)
      return "#{name}: #{Schema::KEY_ENUM}" if property[Schema::KEY_ENUM]?
      return "#{name}: #{Schema::KEY_ANY_OF}" if property[Schema::KEY_ANY_OF]?
      return "#{name}: #{Schema::KEY_ANY_KEY}" if property[Schema::KEY_ANY_KEY]? && !hash_entry(property)

      types = property[Schema::KEY_TYPE]?.try(&.as_a?).try { |list| list.compact_map(&.as_s?) - [Schema::TYPE_NULL] }
      "#{name}: #{types.join(" | ")}" if types && types.size > 1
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
