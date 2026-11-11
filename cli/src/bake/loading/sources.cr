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
      errors = [] of Error
      read = [] of {JsonText, JSON::Any}
      trees.each do |source, folder|
        (collecting(errors) { texts(source, folder) } || [] of JsonText).each do |text|
          json = collecting(errors) { text.parse } || next
          errors.concat(mismatches(text, json, schema))
          read << {text, json}
        end
      end
      Errors.fail(errors)
      return Domain::Tree.empty if read.empty?

      first = read.first[0].shown
      merged = read.first[1]
      read[1..].each { |_, json| Domain::Merge.merge(merged, json, schema) }

      begin
        Domain::Tree.from_json(merged, schema).tap(&.source=(first.to_s))
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(first.to_s, error.message.to_s)
      end
    end

    # A text's values of a type their attribute doesn't take, each an error
    # at the text.
    private def mismatches(text : JsonText, json : JSON::Any, schema : Domain::Schema) : Array(Error)
      Domain::Tree.mismatches(json, schema).map do |field, types, given|
        Baking::TypeMismatchError.new(text.origin || text.shown, field, types, Domain::Naming.article(given)).as(Error)
      end
    end

    # Runs a step of loading, keeping its error so the next one still runs.
    private def collecting(errors : Array(Error), & : -> T) : T? forall T
      yield
    rescue error : Error
      errors << error
      nil
    end

    # The last imported schema, with what each written block adds to it, in
    # require order, every error in it reported at once.
    private def schema : Domain::Schema?
      schemas = @sources.select { |source, _| source.kind == Parsing::TokenNonterminals::SCHEMA }
      return nil if schemas.empty?

      errors = [] of Error
      imported = schemas.reverse.find { |source, _| source.block.nil? }
      schema = imported ? imported_schema(*imported, errors) : Domain::Schema.empty
      blocks = schemas.compact_map { |source, _| source.block }
      blocks.each { |block| block.kinds.each { |kind| schema.define(kind.name) } }
      blocks.each { |block| declare(schema, nil, block, errors) }
      Errors.fail(errors)

      schema
    end

    private def imported_schema(source : Syntax::Source, folder : Path, errors : Array(Error)) : Domain::Schema
      text = read(source, folder)
      json = text.parse

      begin
        Domain::Schema.from_json(json, text.shown).tap { |schema| errors.concat(schema.errors) }
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(text.shown, error.message.to_s)
      end
    end

    # A primitive, or a kind, the child node's: its kind's name, nil for a
    # primitive or a list of them, and an error for any other name nothing
    # defines. The ID is a string.
    private def check_type(schema : Domain::Schema, keyword : String?, attribute : Syntax::SchemaAttribute) : String?
      if attribute.name == Domain::Node::ID_ATTRIBUTE && (attribute.type != Domain::Schema::ID_TYPE || attribute.list || attribute.mark)
        raise Domain::IdTypeError.new(attribute.type_position, keyword || Domain::Schema::ROOT_SHOWN, attribute.name)
      end
      if attribute.mark && attribute.list && attribute.default
        raise Domain::UntypedMarkListError.new(attribute.type_position, attribute.name)
      end

      primitives = Parsing::SchemaBlockParser::PRIMITIVES
      return nil if primitives.includes?(attribute.type)

      schema.kind(attribute.type).try do |kind|
        raise Domain::MarkOfNodeError.new(attribute.type_position, attribute.name, kind.keyword) if attribute.mark

        return kind.name
      end

      raise UnknownTypeError.new(attribute.type_position, attribute.type, primitives + schema.keywords)
    end

    # A block's attributes go on its kind, the root's at the top; a kind
    # inside a kind isn't built yet. A list starts empty.
    private def declare(
      schema : Domain::Schema,
      keyword : String?,
      block : Syntax::SchemaBlock,
      errors : Array(Error),
    ) : Nil
      block.attributes.each do |attribute|
        collecting(errors) do
          node = check_type(schema, keyword, attribute)
          items = [attribute.type] if attribute.list && !node
          types = node ? [] of String : [items ? Domain::Schema::LIST_TYPE : attribute.type]
          types << Domain::Schema::OPTIONAL if attribute.optional
          # A list is never required: it stays missing until a rule adds to it.
          required_at = attribute.optional || attribute.list ? nil : attribute.position
          default = attribute.list ? JSON::Any.new([] of JSON::Any) : attribute.default
          schema.declare(keyword, attribute.name, types, required_at, default, attribute.mark, node, attribute.list, items)
        end
      end

      block.kinds.each do |kind|
        collecting(errors) do
          raise Diagnostics::NotSupportedError.new(kind.position, "#{kind.name} { ... }") if keyword

          declare(schema, kind.name, kind.block, errors)
        end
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
