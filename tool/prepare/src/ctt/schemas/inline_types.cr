module Ctt::Schemas
  class InlineTypes
    def self.flatten(block : Syntax::SchemaBlock) : Syntax::SchemaBlock
      block.copy_with(node_types: block.node_types.flat_map { |node_type| hoisted(node_type, nil) })
    end

    getter? any : Bool

    def initialize(@keywords : Set(String))
      @any = @keywords.any?(&.includes?(Schema::NAME_NESTED))
    end

    def resolved(attribute : Syntax::SchemaAttribute, keyword : String?) : Syntax::SchemaAttribute
      return attribute unless keyword

      attribute.copy_with(type: attribute.type.renamed { |name| named(name, [keyword] of String) })
    end

    def named(name : String, around : Array(String)) : String
      around.each do |type|
        owners(type).each do |owner|
          inline = "#{owner}#{Schema::NAME_NESTED}#{name}"
          return inline if @keywords.includes?(inline)
        end
      end

      name
    end

    private def self.hoisted(node_type : Syntax::SchemaNodeType, owner : String?) : Array(Syntax::SchemaNodeType)
      return family(node_type) if node_type.family

      name = owner ? "#{owner}#{Schema::NAME_NESTED}#{node_type.name}" : node_type.name
      inline = node_type.block.node_types
      own = node_type.copy_with(name: name, block: node_type.block.copy_with(node_types: [] of Syntax::SchemaNodeType))

      [own] + inline.flat_map { |nested| hoisted(nested, name) }
    end

    private def self.family(node_type : Syntax::SchemaNodeType) : Array(Syntax::SchemaNodeType)
      members = node_type.block.node_types.map { |member| hoisted(member, nil) }
      block = node_type.block.copy_with(node_types: members.map(&.first))

      [node_type.copy_with(block: block)] + members.flat_map { |hoisted| hoisted[1..] }
    end

    private def owners(keyword : String) : Array(String)
      words = keyword.split(Schema::NAME_NESTED)
      (1..words.size).map { |size| words.first(size).join(Schema::NAME_NESTED) }.reverse
    end
  end
end
