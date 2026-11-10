module Bake::Loading
  # The source schema and tree the sheets import: the last schema wins, and
  # without a tree the run's tree is empty.
  class Sources
    def initialize(@sources : Array({Syntax::Source, Path}), @base : Path, @libs : Array(Path))
    end

    # Without `with_tree`, only the schema loads; a tree still needs a
    # schema.
    def load(with_tree : Bool = true) : {Domain::Schema?, Domain::Tree}
      schema = self.schema
      return {schema, tree(schema)} if with_tree

      first = @sources.find { |source, _| source.kind == Parsing::TokenNonterminals::TREE }
      raise MissingSchemaError.new(first[0].position) if first && !schema

      {schema, Domain::Tree.empty}
    end

    # Every imported tree in require order, each file of a glob in path order,
    # merged by id.
    private def tree(schema : Domain::Schema?) : Domain::Tree
      trees = @sources.select { |source, _| source.kind == Parsing::TokenNonterminals::TREE }
      return Domain::Tree.empty if trees.empty?

      schema || raise MissingSchemaError.new(trees.first[0].position)
      merged = nil.as(JSON::Any?)
      first = nil.as(String?)
      trees.each do |source, folder|
        texts(source, folder).each do |text|
          json = text.parse
          first ||= text.shown
          merged ? Domain::Merge.merge(merged, json, schema) : (merged = json)
        end
      end

      return Domain::Tree.empty unless merged

      begin
        Domain::Tree.from_json(merged, schema).tap(&.source=(first.to_s))
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(first.to_s, error.message.to_s)
      end
    end

    # The last imported schema, with what each written block adds to it, in
    # require order.
    private def schema : Domain::Schema?
      schemas = @sources.select { |source, _| source.kind == Parsing::TokenNonterminals::SCHEMA }
      return nil if schemas.empty?

      imported = schemas.reverse.find { |source, _| source.block.nil? }
      schema = imported ? imported_schema(*imported) : Domain::Schema.empty
      schemas.each { |source, _| source.block.try { |block| declare(schema, nil, block) } }

      schema
    end

    private def imported_schema(source : Syntax::Source, folder : Path) : Domain::Schema
      text = read(source, folder)
      json = text.parse

      begin
        Domain::Schema.from_json(json, text.shown)
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(text.shown, error.message.to_s)
      end
    end

    # A primitive; a kind is a child node, not built yet, and any other name
    # nothing defines.
    private def check_type(schema : Domain::Schema, attribute : Syntax::SchemaAttribute) : Nil
      primitives = Parsing::SchemaBlockParser::PRIMITIVES
      return if primitives.includes?(attribute.type)
      raise Diagnostics::NotSupportedError.new(attribute.type_position, attribute.type) if schema.kind(attribute.type)

      raise UnknownTypeError.new(attribute.type_position, attribute.type, primitives + schema.keywords)
    end

    # A block's attributes go on its kind, the root's at the top; a kind
    # inside a kind isn't built yet.
    private def declare(schema : Domain::Schema, keyword : String?, block : Syntax::SchemaBlock) : Nil
      block.attributes.each do |attribute|
        check_type(schema, attribute)
        types = [attribute.type]
        types << Domain::Schema::OPTIONAL if attribute.optional
        required_at = attribute.optional || attribute.default ? nil : attribute.position
        schema.declare(keyword, attribute.name, types, required_at, attribute.default, attribute.mark)
      end
      block.kinds.each do |kind|
        raise Diagnostics::NotSupportedError.new(kind.position, "#{kind.name} { ... }") if keyword

        schema.define(kind.name)
        declare(schema, kind.name, kind.block)
      end
    end

    # The source's first text; a schema reads one.
    private def read(source : Syntax::Source, folder : Path) : JsonText
      texts(source, folder).first? || raise MissingSourceFileError.new(source.position, source.kind)
    end

    # A glob `src` reads every file it matches, in path order; nothing is fine.
    private def texts(source : Syntax::Source, folder : Path) : Array(JsonText)
      if json = source.json
        return [JsonText.new(json.position.file, json.text, json.position)]
      end

      src = source.src.not_nil!
      return Paths.glob(src.text, folder, @libs).map { |file| file_text(file) } if src.text.includes?(Bundle::ANY)

      path = Paths.resolve(src.text, folder, @libs)
      raise MissingFileError.new(src.position, src.text) unless path && File.file?(path)

      [file_text(path)]
    end

    private def file_text(path : Path) : JsonText
      JsonText.new(path.relative_to(@base).to_posix.to_s, File.read(path))
    end
  end
end
