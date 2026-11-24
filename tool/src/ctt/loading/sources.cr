module Ctt::Loading
  class Sources
    def initialize(
      @sources : Array({Syntax::Source, Path}),
      @base : Path,
      @libs : Array(Path),
      @id : String,
    )
    end

    def load(with_tree : Bool = true) : {Domain::Schema?, Domain::Tree}
      schema = self.schema
      return {schema, tree(schema)} if with_tree

      first = @sources.find { |source, _| source.kind == Parsing::TokenNonterminals::FILE_TREE }
      raise MissingSchemaError.new(first[0].position) if first && !schema

      {schema, Domain::Tree.empty}
    end

    private def tree(schema : Domain::Schema?) : Domain::Tree
      trees = @sources.select { |source, _| source.kind == Parsing::TokenNonterminals::FILE_TREE }
      return Domain::Tree.empty if trees.empty?

      schema || raise MissingSchemaError.new(trees.first[0].position)
      errors = [] of Error
      read = [] of {JsonText, JSON::Any}
      trees.each do |source, folder|
        placement = source.placement
        next if placement && Diagnostics::Collecting.collect(errors) { check_wildcards(source, placement) }.nil?

        (Diagnostics::Collecting.collect(errors) { texts(source, folder) } || [] of JsonText).each do |text|
          json = Diagnostics::Collecting.collect(errors) { text.parse } || next
          if placement
            keyless = [] of Domain::TreeIdCheck::Keyless
            json = JSON::Any.new(placed(placement, json, text.captures, schema.root, schema, keyless))
            at = text.origin || text.shown
            errors.concat(keyless.map { |key| Transforming::GeneratedIdError.new(at, key.node_type, key.key).as(Error) })
          end
          errors.concat(mismatches(text, json, schema))
          errors.concat(duplicates(text, json, schema))
          read << {text, json}
        end
      end

      Errors.fail(files_first(errors))
      return Domain::Tree.empty if read.empty?

      first = read.first[0].shown
      merged = read.first[1]
      read[1..].each do |text, json|
        Domain::Merge.merge(merged, json, schema)
        errors.concat(duplicates(text, merged, schema))
      end
      Errors.fail(errors)

      tree = begin
        Domain::Tree.from_json(merged, schema).tap(&.source=(first.to_s))
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(first.to_s, error.message.to_s)
      end
      Errors.fail(wrong_references(tree, read.first[0]))

      tree
    end

    private def files_first(errors : Array(Error)) : Array(Error)
      in_files, in_sheets = errors.partition { |error| error.diagnostic.line.nil? }

      in_files + in_sheets
    end

    private def wrong_references(tree : Domain::Tree, text : JsonText) : Array(Error)
      at = text.origin || text.shown
      tree.wrong_references.map do |wrong|
        pointed = Domain::Naming.kebab(wrong.node.node_type.references[wrong.field])
        Transforming::WrongNodeTypeError.new(at, Domain::Naming.kebab(wrong.field), pointed, wrong.target).as(Error)
      end
    end

    private def check_wildcards(source : Syntax::Source, placement : Syntax::Placement) : Bool
      pattern = source.src.not_nil!.text
      count = Paths.wildcards(pattern)
      placement.places.each do |place|
        place.match.try do |match|
          raise MissingWildcardError.new(match.position, match.text, pattern, count) unless 1 <= match.index <= count
        end

        place.placement.try { |inner| check_wildcards(source, inner) }
      end

      true
    end

    private def placed(
      placement : Syntax::Placement,
      content : JSON::Any,
      captures : Array(String),
      node_type : Domain::NodeType?,
      schema : Domain::Schema,
      keyless : Array(Domain::TreeIdCheck::Keyless),
    ) : Hash(String, JSON::Any)
      placement.places.each_with_object({} of String => JSON::Any) do |place, json|
        field = node_type.try(&.field(place.name)) || Domain::Naming.camel(place.name)
        held = node_type.try { |known| schema.held(known, field) }
        value = place.placement.try do |inner|
          JSON::Any.new(placed(inner, content, captures, held, schema, keyless))
        end || content
        place.match.try { |match| value = keyed(value, captures[match.index - 1], node_type, field, held, keyless) }
        json[field] = value
      end
    end

    private def keyed(
      value : JSON::Any,
      key : String,
      node_type : Domain::NodeType?,
      field : String,
      held : Domain::NodeType?,
      keyless : Array(Domain::TreeIdCheck::Keyless),
    ) : JSON::Any
      listed = node_type && held && node_type.list?(field) && !node_type.hash?(field)
      return JSON::Any.new({key => value}) unless listed && (object = value.as_h?)

      child = held.not_nil!
      keyless << Domain::TreeIdCheck::Keyless.new(Domain::Naming.kebab(child.name), key) unless child.id_field

      JSON::Any.new([JSON::Any.new(object.merge({child.id_key => JSON::Any.new(key)}))])
    end

    private def mismatches(text : JsonText, json : JSON::Any, schema : Domain::Schema) : Array(Error)
      at = text.origin || text.shown
      Domain::TreeTypeCheck.new(schema).check(json).map do |mismatch|
        Transforming::TypeMismatchError.new(at, mismatch.field, mismatch.types, mismatch.given).as(Error)
      end
    end

    private def duplicates(text : JsonText, json : JSON::Any, schema : Domain::Schema) : Array(Error)
      check = Domain::TreeIdCheck.new(schema)
      at = text.origin || text.shown
      duplicated = check.check(json).map do |duplicate|
        Transforming::DuplicateIdError.new(at, duplicate.field, duplicate.id, duplicate.holder).as(Error)
      end
      keyless = check.keyless.map { |key| Transforming::GeneratedIdError.new(at, key.node_type, key.key).as(Error) }

      duplicated + keyless
    end

    private def schema : Domain::Schema?
      schemas = @sources.select { |source, _| source.kind == Parsing::TokenNonterminals::FILE_SCHEMA }
      return nil if schemas.empty?

      errors = [] of Error
      imported_at = schemas.rindex { |source, _| source.block.nil? }
      read = imported_at.try { |at| Diagnostics::Collecting.collect(errors) { imported_schema(*schemas[at], errors) } }
      schema = read || Domain::Schema.empty(@id)
      before_file = imported_at.try { |at| schemas[0...at].count { |source, _| source.block } } || 0
      SchemaBlocks.new(schema, errors).declare(schemas.compact_map { |source, _| source.block }, before_file)
      Errors.fail(errors)

      schema
    end

    private def imported_schema(source : Syntax::Source, folder : Path, errors : Array(Error)) : Domain::Schema
      text = read(source, folder)
      json = text.parse

      begin
        Domain::Schema.from_json(json, text.shown, @id).tap do |schema|
          errors.concat(schema.errors)
          Domain::TreeTypeCheck.new(schema).check_defaults.each do |mismatch|
            errors << Transforming::TypeMismatchError.new(text.shown, mismatch.field, mismatch.types, mismatch.given)
          end
        end
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(text.shown, error.message.to_s)
      end
    end

    private def read(source : Syntax::Source, folder : Path) : JsonText
      src = source.src.not_nil!
      texts(source, folder).first? || raise MissingFileError.new(src.position, src.text)
    end

    private def texts(source : Syntax::Source, folder : Path) : Array(JsonText)
      if json = source.json
        return [JsonText.new(json.position.file, json.text, json.position)]
      end

      src = source.src.not_nil!
      if Paths.glob?(src.text)
        return Paths.glob(src.text, folder, @libs).map { |file| file_text(file, captures(src.text, folder, file)) }
      end

      path = Paths.file(src.text, folder, @libs) || raise MissingFileError.new(src.position, src.text)

      [file_text(path)]
    end

    private def captures(text : String, folder : Path, file : Path) : Array(String)
      Paths.candidates(text, folder, @libs).each do |pattern|
        found = Paths.captures(pattern, file)
        return found unless found.empty?
      end

      [] of String
    end

    private def file_text(path : Path, captures : Array(String) = [] of String) : JsonText
      JsonText.new(Paths.shown(path, @base), File.read(path), captures: captures)
    end
  end
end
