module Ctt::Loading
  # What schema blocks declare, applied to the schema: a block's attributes
  # go on its node type, the root's at the top, each declared by its type's
  # overload. A node type inside a node type isn't built yet.
  class SchemaBlocks
    PRIMITIVES = Parsing::SchemaBlockParser::PRIMITIVES
    EMPTY_LIST = JSON::Any.new([] of JSON::Any)

    # Errors go into `errors`, so every block's are reported at once.
    def initialize(@schema : Domain::Schema, @errors : Array(Error))
    end

    # Every block's node types first, so any attribute may name any node type.
    def declare(blocks : Array(Syntax::SchemaBlock)) : Nil
      blocks.each { |block| block.node_types.each { |node_type| @schema.define(node_type.name) } }
      blocks.each { |block| declare(nil, block) }
    end

    private def declare(keyword : String?, block : Syntax::SchemaBlock) : Nil
      block.attributes.each do |attribute|
        collecting { declare(keyword, attribute, attribute.type) }
      end

      block.node_types.each do |node_type|
        collecting do
          raise Diagnostics::NotSupportedError.new(node_type.position, "#{node_type.name} { ... }") if keyword

          declare(node_type.name, node_type.block)
        end
      end
    end

    # `note: string?;`, a primitive, or `ui-route: ui-route?;`, a child
    # node, one or a list of them.
    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::NamedType) : Nil
      node_type = node_type_or_primitive(type.name, type.position)
      return declare_value(keyword, attribute, type.name, nil) unless node_type

      refuse_id(keyword, attribute)

      types = attribute.optional ? [Domain::Schema::OPTIONAL] : [] of String
      default = EMPTY_LIST if attribute.list
      required_at = required_at(attribute)
      @schema.declare(keyword, attribute.name, types, required_at, default, node: node_type.name, list: attribute.list)
    end

    # `visible: true;`: a primitive with its default.
    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::LiteralType) : Nil
      declare_value(keyword, attribute, type.primitive, type.default)
    end

    # `entity: mark?;`: a primitive given in the build phase; a list of
    # marks takes a type, and never a node type.
    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::MarkType) : Nil
      raise Domain::UntypedMarkListError.new(type.position, attribute.name) if attribute.list && type.default
      if node_type = node_type_or_primitive(type.held, type.position)
        raise Domain::MarkOfNodeError.new(type.position, attribute.name, node_type.keyword)
      end

      declare_value(keyword, attribute, type.held, type.default, mark: true)
    end

    # `sort-by: ref(property)?;`: a ref ID, a string, naming a node of a
    # node type the schema has; `ref(class)*`, a list of them.
    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute, type : Syntax::RefType) : Nil
      refuse_id(keyword, attribute)
      node_type = @schema.node_type(type.node_type)
      raise Transforming::UnknownNodeTypeError.new(type.position, type.node_type, @schema.keywords) unless node_type

      items = [Domain::Schema::REF_TYPE] if attribute.list
      types = [items ? Domain::Schema::LIST_TYPE : Domain::Schema::REF_TYPE]
      types << Domain::Schema::OPTIONAL if attribute.optional
      default = EMPTY_LIST if attribute.list
      @schema.declare(
        keyword,
        attribute.name,
        types,
        required_at(attribute),
        default,
        items: items,
        ref: node_type.name,
      )
    end

    # A primitive, one or a list of them; the ID is a single string.
    private def declare_value(
      keyword : String?,
      attribute : Syntax::SchemaAttribute,
      primitive : String,
      default : JSON::Any?,
      mark : Bool = false,
    ) : Nil
      refuse_id(keyword, attribute) if primitive != Domain::Schema::ID_TYPE || attribute.list || mark

      items = [primitive] if attribute.list
      types = [items ? Domain::Schema::LIST_TYPE : primitive]
      types << Domain::Schema::OPTIONAL if attribute.optional
      default = EMPTY_LIST if attribute.list
      @schema.declare(keyword, attribute.name, types, required_at(attribute), default, mark, items: items)
    end

    # The node type a name means, nil for a primitive, and an error for any
    # other name nothing defines.
    private def node_type_or_primitive(name : String, position : Position) : Domain::NodeType?
      return nil if PRIMITIVES.includes?(name)

      @schema.node_type(name) || raise UnknownTypeError.new(position, name, PRIMITIVES + @schema.keywords)
    end

    # The ID takes only a string.
    private def refuse_id(keyword : String?, attribute : Syntax::SchemaAttribute) : Nil
      return unless Domain::Naming.key(attribute.name) == Domain::Naming.key(@schema.id)

      raise Domain::IdTypeError.new(attribute.type.position, keyword || Domain::Schema::ROOT_SHOWN, attribute.name)
    end

    # Where a required attribute is declared; an optional one or a list,
    # which stays missing until a rule adds to it, is never required.
    private def required_at(attribute : Syntax::SchemaAttribute) : Position?
      attribute.optional || attribute.list ? nil : attribute.position
    end

    # Runs a declaration, keeping its error so the next one still runs.
    private def collecting(& : ->) : Nil
      yield
    rescue error : Error
      @errors << error
    end
  end
end
