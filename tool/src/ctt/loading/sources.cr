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
        placement = source.placement
        next if placement && collecting(errors) { check_wildcards(source, placement) }.nil?

        (collecting(errors) { texts(source, folder) } || [] of JsonText).each do |text|
          json = collecting(errors) { text.parse } || next
          json = JSON::Any.new(placed(placement, json, text.captures, schema.root, schema)) if placement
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
        Domain::Tree.from_json(merged, schema).tap(&.source=(first.to_s))
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(first.to_s, error.message.to_s)
      end
    end

    # Each `match(n)` names a wildcard the pattern has.
    private def check_wildcards(source : Syntax::Source, placement : Syntax::Placement) : Bool
      pattern = source.src.not_nil!.text
      count = Paths.wildcards(pattern)
      placement.places.each do |place|
        place.match.try do |match|
          raise MissingWildcardError.new(match.position, match.index, pattern, count) unless 1 <= match.index <= count
        end
        place.placement.try { |inner| check_wildcards(source, inner) }
      end

      true
    end

    # One file's JSON where a placement puts it: each place's attribute holds
    # the file, or its block's JSON; a match keys it, an entry of a hash, or
    # an item of a list holding the key as its ID.
    private def placed(
      placement : Syntax::Placement,
      content : JSON::Any,
      captures : Array(String),
      node_type : Domain::NodeType?,
      schema : Domain::Schema,
    ) : Hash(String, JSON::Any)
      placement.places.each_with_object({} of String => JSON::Any) do |place, json|
        field = node_type.try(&.field(place.name)) || Domain::Naming.camel(place.name)
        held = node_type.try(&.held(field)).try { |name| schema.node_types[name]? }
        value = place.placement.try { |inner| JSON::Any.new(placed(inner, content, captures, held, schema)) } || content
        place.match.try { |match| value = keyed(value, captures[match.index - 1], node_type, field, held) }
        json[field] = value
      end
    end

    private def keyed(
      value : JSON::Any,
      key : String,
      node_type : Domain::NodeType?,
      field : String,
      held : Domain::NodeType?,
    ) : JSON::Any
      listed = node_type && held && node_type.list?(field) && !node_type.hash?(field)
      return JSON::Any.new({key => value}) unless listed && (object = value.as_h?)

      JSON::Any.new([JSON::Any.new(object.merge({held.not_nil!.id_key => JSON::Any.new(key)}))])
    end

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

    private def duplicates(text : JsonText, json : JSON::Any, schema : Domain::Schema) : Array(Error)
      Domain::Tree.duplicates(json, schema).map do |field, id, holder|
        Transforming::DuplicateIdError.new(text.origin || text.shown, field, id, holder).as(Error)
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
    # require order.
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
      if Paths.glob?(src.text)
        return Paths.glob(src.text, folder, @libs).map { |file| file_text(file, captures(src.text, folder, file)) }
      end

      path = Paths.resolve(src.text, folder, @libs)
      raise MissingFileError.new(src.position, src.text) unless path && File.file?(path)

      [file_text(path)]
    end

    # What a glob's wildcards matched in a file it found, by the first place
    # whose pattern matches it.
    private def captures(text : String, folder : Path, file : Path) : Array(String)
      Paths.candidates(text, folder, @libs).each do |pattern|
        found = Paths.captures(pattern, file)
        return found unless found.empty?
      end

      [] of String
    end

    private def file_text(path : Path, captures : Array(String) = [] of String) : JsonText
      JsonText.new(path.relative_to(@base).to_posix.to_s, File.read(path), captures: captures)
    end
  end
end
