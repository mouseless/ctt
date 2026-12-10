module Ctt::Schemas
  class SchemaBlocks
    getter schema : Schemas::Schema
    getter errors : Array(Error)
    @before_file = false

    def initialize(@schema : Schemas::Schema, @errors : Array(Error), @tree : Trees::TreeName)
    end

    def declare(readers : Array(Imports::SchemaReader)) : Nil
      blocks = readers.map { |reader| {reader.read, reader} }
      readers.each { |reader| @errors.concat(reader.errors) }
      blocks.each { |block, _| define(block) }
      blocks.each do |block, reader|
        @before_file = reader.before_file?
        declare(nil, block)
      end

      DeclareRelations.new(@schema, @errors).execute
    end

    private def define(block : Syntax::SchemaBlock) : Nil
      block.node_types.each { |node_type| @schema.define(node_type.name, node_type.exact, node_type.key) }
    end

    private def declare(keyword : String?, block : Syntax::SchemaBlock) : Nil
      members = block.attributes + block.node_types
      members.sort_by { |member| {member.position.line, member.position.column} }.each do |member|
        declare(keyword, member)
      end
    end

    private def declare(keyword : String?, attribute : Syntax::SchemaAttribute) : Nil
      declaration = DeclareAttribute.new(@schema, @tree, @before_file, keyword, attribute, @errors)
      Diagnostics::Collecting.collect(@errors) { declaration.execute }
    end

    private def declare(keyword : String?, node_type : Syntax::SchemaNodeType) : Nil
      Diagnostics::Collecting.collect(@errors) do
        raise Diagnostics::NotSupportedError.new(node_type.position, written(node_type)) if keyword

        declare(node_type.name, node_type.block)
      end
    end

    private def written(node_type : Syntax::SchemaNodeType) : String
      node_type.bare ? "#{node_type.name};" : "#{node_type.name} { ... }"
    end
  end
end
