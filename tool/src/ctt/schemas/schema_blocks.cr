module Ctt::Schemas
  class SchemaBlocks
    EMPTY_LIST = JSON::Any.new([] of JSON::Any)
    EMPTY_HASH = JSON::Any.new({} of String => JSON::Any)

    def initialize(@schema : Schemas::Schema, @errors : Array(Error))
    end

    @before_file = false

    def declare(blocks : Array(Syntax::SchemaBlock), written_before_file : Int32 = 0) : Nil
      blocks.each { |block| block.node_types.each { |node_type| @schema.define(node_type.name, node_type.exact) } }
      blocks.each_with_index do |block, at|
        @before_file = at < written_before_file
        declare(nil, block)
      end
    end

    private def declare(keyword : String?, block : Syntax::SchemaBlock) : Nil
      block.attributes.each do |attribute|
        Diagnostics::Collecting.collect(@errors) { declare(keyword, attribute, attribute.type) }
      end

      block.node_types.each do |node_type|
        Diagnostics::Collecting.collect(@errors) do
          raise Diagnostics::NotSupportedError.new(node_type.position, written(node_type)) if keyword

          declare(node_type.name, node_type.block)
        end
      end
    end

    private def written(node_type : Syntax::SchemaNodeType) : String
      node_type.bare ? "#{node_type.name};" : "#{node_type.name} { ... }"
    end

    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::NamedType) : Nil
      node_type = node_type_or_primitive(type.name, type.position, type.exact)
      return declare_value(keyword, attribute, type.name, nil) unless node_type

      refuse_id(keyword, attribute)

      list = attribute.list || hash?(attribute)
      declare_attribute(keyword, attribute, [] of String, list ? EMPTY_LIST : nil, node: node_type.name, list: list)
    end

    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::LiteralType) : Nil
      declare_value(keyword, attribute, type.primitive, type.default)
    end

    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::MarkType) : Nil
      if type.default && (attribute.list || hash?(attribute))
        raise Schemas::UntypedMarksError.new(type.position, attribute.name, collection_name(attribute))
      end

      if node_type = node_type_or_primitive(type.held, type.position)
        raise Schemas::MarkOfNodeError.new(type.position, attribute.name, node_type.keyword)
      end

      declare_value(keyword, attribute, type.held, type.default, mark: true)
    end

    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::RefType) : Nil
      attribute.hash.try { |position| raise Schemas::RefHashError.new(position, attribute.name) }
      refuse_id(keyword, attribute)
      node_type = @schema.node_type(type.node_type)
      raise Schemas::UnknownNodeTypeError.new(type.position, type.node_type, @schema.keywords) unless node_type

      items = [Schemas::Schema::REF_TYPE] if attribute.list
      types = [items ? Schemas::Schema::TYPE_LIST : Schemas::Schema::REF_TYPE]
      default = EMPTY_LIST if attribute.list
      declare_attribute(keyword, attribute, types, default, items: items, ref: node_type.name)
    end

    private def declare_value(
      keyword : String?,
      attribute : Syntax::SchemaAttribute,
      primitive : String,
      default : JSON::Any?,
      mark : Bool = false,
    ) : Nil
      collection = attribute.list || hash?(attribute)
      refuse_id(keyword, attribute) if primitive != Schemas::Schema::TYPE_ID || collection || mark

      items = [primitive] if collection
      types = [collection ? collection_type(attribute) : primitive]
      declare_attribute(keyword, attribute, types, empty_collection(attribute) || default, mark: mark, items: items)
    end

    private def declare_attribute(
      keyword : String?,
      attribute : Syntax::SchemaAttribute,
      types : Array(String),
      default : JSON::Any?,
      **holds,
    ) : Nil
      return if @before_file && @schema.declared?(keyword, attribute.name)

      types += [Schemas::Schema::TYPE_NULL] if attribute.optional
      declared = Attributes::AttributeDeclaration.new(
        attribute.name, types, required_at(attribute), default, **holds, hash: hash?(attribute), exact: attribute.exact)

      @schema.declare(keyword, declared)
    end

    private def hash?(attribute : Syntax::SchemaAttribute) : Bool
      !attribute.hash.nil?
    end

    private def collection_name(attribute : Syntax::SchemaAttribute) : String
      hash?(attribute) ? "hash" : "list"
    end

    private def collection_type(attribute : Syntax::SchemaAttribute) : String
      hash?(attribute) ? Schemas::Schema::TYPE_HASH : Schemas::Schema::TYPE_LIST
    end

    private def empty_collection(attribute : Syntax::SchemaAttribute) : JSON::Any?
      return EMPTY_HASH if hash?(attribute)

      EMPTY_LIST if attribute.list
    end

    private def node_type_or_primitive(name : String, position : Position, exact : Bool = false) : Schemas::NodeType?
      primitives = Schemas::Schema::TYPE_PRIMITIVES
      return nil if !exact && primitives.includes?(name)

      @schema.node_type(name) || raise UnknownTypeError.new(position, name, primitives + @schema.keywords)
    end

    private def refuse_id(keyword : String?, attribute : Syntax::SchemaAttribute) : Nil
      return unless @schema.id?(attribute.name)

      raise Schemas::IdTypeError.new(attribute.type.position, keyword || Schemas::Schema::ROOT_SHOWN, attribute.name)
    end

    private def required_at(attribute : Syntax::SchemaAttribute) : Position?
      attribute.optional || attribute.list || hash?(attribute) ? nil : attribute.position
    end
  end
end
