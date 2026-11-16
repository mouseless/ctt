module Ctt::Loading
  # The source schema and tree the sheets import: the last schema wins, and
  # without a tree the run's tree is empty.
  class Sources
    # `id` names the attribute holding a node's ID.
    def initialize(
      @sources : Array({Syntax::Source, Path}),
      @base : Path,
      @libs : Array(Path),
      @id : String,
    )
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
          errors.concat(duplicates(text, json, schema))
          read << {text, json}
        end
      end
      Errors.fail(errors)
      return Domain::Tree.empty if read.empty?

      first = read.first[0].shown
      merged = read.first[1]
      read[1..].each { |_, json| Domain::Merge.merge(merged, json, schema) }

      begin
        Domain::Tree.from_json(merged, schema, read.first[0].origin || first).tap(&.source=(first.to_s))
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(first.to_s, error.message.to_s)
      end
    end

    # A text's values of a type their attribute doesn't take, each an error
    # at the text.
    private def mismatches(text : JsonText, json : JSON::Any, schema : Domain::Schema) : Array(Error)
      Domain::Tree.mismatches(json, schema).map do |field, types, given|
        Transforming::TypeMismatchError.new(
          text.origin || text.shown,
          field,
          types,
          Domain::Naming.article(given),
        ).as(Error)
      end
    end

    # A text's lists holding an ID twice, each an error at the text.
    private def duplicates(text : JsonText, json : JSON::Any, schema : Domain::Schema) : Array(Error)
      Domain::Tree.duplicates(json, schema).map do |field, id|
        Transforming::DuplicateIdError.new(text.origin || text.shown, field, id).as(Error)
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
      schema = imported ? imported_schema(*imported, errors) : Domain::Schema.empty(@id)
      SchemaBlocks.new(schema, errors).declare(schemas.compact_map { |source, _| source.block })
      Errors.fail(errors)

      schema
    end

    private def imported_schema(source : Syntax::Source, folder : Path, errors : Array(Error)) : Domain::Schema
      text = read(source, folder)
      json = text.parse

      begin
        Domain::Schema.from_json(json, text.shown, @id).tap { |schema| errors.concat(schema.errors) }
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(text.shown, error.message.to_s)
      end
    end

    # The source's first text; a schema reads one.
    private def read(source : Syntax::Source, folder : Path) : JsonText
      src = source.src.not_nil!
      texts(source, folder).first? || raise MissingFileError.new(src.position, src.text)
    end

    # A glob `src` reads every file it matches, in path order; nothing is fine.
    private def texts(source : Syntax::Source, folder : Path) : Array(JsonText)
      if json = source.json
        return [JsonText.new(json.position.file, json.text, json.position)]
      end

      src = source.src.not_nil!
      return Paths.glob(src.text, folder, @libs).map { |file| file_text(file) } if Paths.glob?(src.text)

      path = Paths.resolve(src.text, folder, @libs)
      raise MissingFileError.new(src.position, src.text) unless path && File.file?(path)

      [file_text(path)]
    end

    private def file_text(path : Path) : JsonText
      JsonText.new(path.relative_to(@base).to_posix.to_s, File.read(path))
    end
  end
end
