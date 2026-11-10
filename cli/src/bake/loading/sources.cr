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

      first = @sources.find { |source, _| source.kind == Parsing::ImportParser::TREE }
      raise TreeWithoutSchemaError.new(first[0].position) if first && !schema

      {schema, Domain::Tree.empty}
    end

    # Every imported tree in require order, each file of a glob in path order,
    # merged by id.
    private def tree(schema : Domain::Schema?) : Domain::Tree
      trees = @sources.select { |source, _| source.kind == Parsing::ImportParser::TREE }
      return Domain::Tree.empty if trees.empty?

      schema || raise TreeWithoutSchemaError.new(trees.first[0].position)
      merged = nil.as(JSON::Any?)
      first = nil.as(String?)
      trees.each do |source, folder|
        documents(source, folder).each do |shown, text, origin|
          json = parse(text, shown, origin)
          first ||= shown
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

    private def schema : Domain::Schema?
      source, folder = @sources.reverse.find { |source, _| source.kind == Parsing::ImportParser::SCHEMA } || return nil
      shown, text, origin = read(source, folder)
      json = parse(text, shown, origin)

      begin
        Domain::Schema.from_json(json)
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(shown, error.message.to_s)
      end
    end

    # The file shown in errors, its text and, for inline JSON, where it starts.
    private def read(source : Syntax::Source, folder : Path) : {String, String, Position?}
      documents(source, folder).first? || raise MissingSourceFileError.new(source.position, source.kind)
    end

    # A glob `src` reads every file it matches, in path order; nothing is fine.
    private def documents(source : Syntax::Source, folder : Path) : Array({String, String, Position?})
      if json = source.json
        return [{json.position.file, json.text, json.position.as(Position?)}]
      end

      src = source.src.not_nil!
      return Paths.glob(src.text, folder, @libs).map { |file| document(file) } if src.text.includes?(Bundle::ANY)

      path = Paths.resolve(src.text, folder, @libs)
      raise MissingFileError.new(src.position, src.text) unless path && File.file?(path)

      [document(path)]
    end

    private def document(path : Path) : {String, String, Position?}
      {path.relative_to(@base).to_posix.to_s, File.read(path), nil.as(Position?)}
    end

    private def parse(text : String, shown : String, origin : Position?) : JSON::Any
      JSON.parse(text)
    rescue error : JSON::ParseException
      line, column = error.line_number, error.column_number
      if origin
        column += origin.column - 1 if line == 1
        line += origin.line - 1
      end

      raise Diagnostics::InvalidJsonError.new(Position.new(shown, line, column), error.message.to_s)
    end
  end
end
