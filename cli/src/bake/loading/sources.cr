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

    private def schema : Domain::Schema?
      source, folder = @sources.reverse.find { |source, _| source.kind == Parsing::ImportParser::SCHEMA } || return nil
      text = read(source, folder)
      json = text.parse

      begin
        Domain::Schema.from_json(json, text.shown)
      rescue error : ArgumentError
        raise Diagnostics::TreeError.new(text.shown, error.message.to_s)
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
