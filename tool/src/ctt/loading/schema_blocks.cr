module Ctt::Loading
  class SchemaBlocks
    PRIMITIVES = Parsing::SchemaBlockParser::PRIMITIVES
    EMPTY_LIST = JSON::Any.new([] of JSON::Any)
    EMPTY_HASH = JSON::Any.new({} of String => JSON::Any)

    # Errors go into `errors`, so every block's are reported at once.
    def initialize(@schema : Domain::Schema, @errors : Array(Error))
    end

    @before_file = false

    # Every block's node types first, so any attribute may name any node type.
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

    # An inline node type as written: `inner { ... }`, or `inner;` bare.
    private def written(node_type : Syntax::SchemaNodeType) : String
      node_type.bare ? "#{node_type.name};" : "#{node_type.name} { ... }"
    end

    # `note: string?;`, a primitive, or `ui-route: ui-route?;`, a child
    # node, one or a collection of them; a hash of them is a list until it's
    # exported.
    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::NamedType) : Nil
      node_type = node_type_or_primitive(type.name, type.position)
      return declare_value(keyword, attribute, type.name, nil) unless node_type

      refuse_id(keyword, attribute)

      list = attribute.list || hash?(attribute)
      declare_attribute(keyword, attribute, [] of String, list ? EMPTY_LIST : nil, node: node_type.name, list: list)
    end

    # `visible: true;`: a primitive with its default.
    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::LiteralType) : Nil
      declare_value(keyword, attribute, type.primitive, type.default)
    end

    # `entity: mark?;`: a primitive given in the build phase; a list or hash
    # of marks takes a type, and never a node type.
    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::MarkType) : Nil
      if type.default && (attribute.list || hash?(attribute))
        raise Domain::UntypedMarksError.new(type.position, attribute.name, collection_name(attribute))
      end

      if node_type = node_type_or_primitive(type.held, type.position)
        raise Domain::MarkOfNodeError.new(type.position, attribute.name, node_type.keyword)
      end

      declare_value(keyword, attribute, type.held, type.default, mark: true)
    end

    # `sort-by: ref(property)?;`: a ref ID, a string, naming a node of a
    # node type the schema has; `ref(class)*`, a list of them, keyed by ref ID
    # already, so never a hash.
    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::RefType) : Nil
      attribute.hash.try { |position| raise Domain::RefHashError.new(position, attribute.name) }
      refuse_id(keyword, attribute)
      node_type = @schema.node_type(type.node_type)
      raise Transforming::UnknownNodeTypeError.new(type.position, type.node_type, @schema.keywords) unless node_type

      items = [Domain::Schema::REF_TYPE] if attribute.list
      types = [items ? Domain::Schema::LIST_TYPE : Domain::Schema::REF_TYPE]
      default = EMPTY_LIST if attribute.list
      declare_attribute(keyword, attribute, types, default, items: items, ref: node_type.name)
    end

    # The ID is a single string.
    private def declare_value(
      keyword : String?,
      attribute : Syntax::SchemaAttribute,
      primitive : String,
      default : JSON::Any?,
      mark : Bool = false,
    ) : Nil
      collection = attribute.list || hash?(attribute)
      refuse_id(keyword, attribute) if primitive != Domain::Schema::ID_TYPE || collection || mark

      items = [primitive] if collection
      types = [collection ? collection_type(attribute) : primitive]
      declare_attribute(keyword, attribute, types, empty_collection(attribute) || default, mark: mark, items: items)
    end

    # An optional attribute's types take `null`.
    private def declare_attribute(
      keyword : String?,
      attribute : Syntax::SchemaAttribute,
      types : Array(String),
      default : JSON::Any?,
      **holds,
    ) : Nil
      return if @before_file && @schema.declared?(keyword, attribute.name)

      types += [Domain::Schema::NULL_TYPE] if attribute.optional
      declared = Domain::AttributeDeclaration.new(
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
      hash?(attribute) ? Domain::Schema::HASH_TYPE : Domain::Schema::LIST_TYPE
    end

    # A collection's default is always empty: `[]`, or `{}` for a hash.
    private def empty_collection(attribute : Syntax::SchemaAttribute) : JSON::Any?
      return EMPTY_HASH if hash?(attribute)

      EMPTY_LIST if attribute.list
    end

    private def node_type_or_primitive(name : String, position : Position) : Domain::NodeType?
      return nil if PRIMITIVES.includes?(name)

      @schema.node_type(name) || raise UnknownTypeError.new(position, name, PRIMITIVES + @schema.keywords)
    end

    # The ID takes only a string.
    private def refuse_id(keyword : String?, attribute : Syntax::SchemaAttribute) : Nil
      return unless @schema.id?(attribute.name)

      raise Domain::IdTypeError.new(attribute.type.position, keyword || Domain::Schema::ROOT_SHOWN, attribute.name)
    end

    # Where a required attribute is declared; an optional one or a
    # collection, which stays missing until a rule adds to it, is never
    # required.
    private def required_at(attribute : Syntax::SchemaAttribute) : Position?
      attribute.optional || attribute.list || hash?(attribute) ? nil : attribute.position
    end
  end
end
