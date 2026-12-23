module Ctt::Schemas
  class SchemaBlocks
    @family_names = Set(String).new
    @declared = {} of String => Position
    @inline = InlineTypes.new(Set(String).new)

    getter schema : Schemas::Schema
    getter errors : Array(Error)

    def initialize(@schema : Schemas::Schema, @errors : Array(Error), @tree : Trees::TreeName)
    end

    def declare(readers : Array(Imports::SchemaReader)) : Nil
      blocks = readers.map { |reader| InlineTypes.flatten(reader.read) }
      readers.each { |reader| @errors.concat(reader.errors) }
      @family_names = blocks.flat_map { |block| block.node_types.select(&.family).map(&.name) }.to_set
      blocks.each { |block| define(block) }
      refuse_empty
      @schema.join_families
      @inline = InlineTypes.new(@schema.keywords.to_set)
      blocks.each { |block| declare(nil, block) }
      @schema.hold_declared
      DeclareRelations.new(@schema, @errors).execute
    end

    private def define(block : Syntax::SchemaBlock) : Nil
      block.node_types.each { |node_type| Diagnostics::Collecting.collect(@errors) { define(node_type) } }
    end

    private def define(node_type : Syntax::SchemaNodeType) : Nil
      return define_family(node_type) if node_type.family
      return if node_type.bare && @family_names.includes?(node_type.name)

      refuse_conflict(node_type, @schema.family?(node_type.name))
      @schema.define(node_type.name, node_type.exact, node_type.key)
    end

    private def define_family(family : Syntax::SchemaNodeType) : Nil
      refuse_conflict(family, !@schema.node_type(family.name).nil?)
      @schema.define_family(family.name, family.block.node_types.map(&.name))
      define(family.block)
    end

    private def refuse_conflict(node_type : Syntax::SchemaNodeType, taken : Bool) : Nil
      declared = @declared[node_type.name] ||= node_type.position
      return unless taken

      raise FamilyConflictError.new(node_type.position, node_type.name, !node_type.family, declared)
    end

    private def refuse_empty : Nil
      @schema.families.each_key do |family|
        @errors << EmptyFamilyError.new(@declared[family], family) if @schema.members(family).empty?
      end
    end

    private def declare(keyword : String?, block : Syntax::SchemaBlock) : Nil
      members = block.attributes + block.node_types
      members.sort_by { |member| {member.position.line, member.position.column} }.each do |member|
        declare(keyword, member)
      end
    end

    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute) : Nil
      declaration = DeclareAttribute.new(
        @schema,
        @tree,
        keyword,
        @inline.resolved(attribute, keyword),
        @errors,
        @inline,
      )
      Diagnostics::Collecting.collect(@errors) { declaration.execute }
    end

    private def declare(keyword : String?, node_type : Syntax::SchemaNodeType) : Nil
      declare(node_type.family ? nil : node_type.name, node_type.block)
    end
  end
end
