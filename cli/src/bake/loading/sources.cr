module Bake::Loading
  # The metamodel and model the sheets define: the last metamodel wins, and
  # without a model the run's model is empty.
  class Sources
    WHERE = / at line \d+, column \d+\z/

    def initialize(@sources : Array({Syntax::Source, Path}), @base : Path, @libs : Array(Path))
    end

    def load : {Domain::Metamodel?, Domain::Model}
      metamodel = self.metamodel

      {metamodel, model(metamodel)}
    end

    # Every `define model` in import order, each file of a glob in path order,
    # merged by id.
    private def model(metamodel : Domain::Metamodel?) : Domain::Model
      models = @sources.select { |source, _| source.kind == Parsing::DefineParser::MODEL }
      return Domain::Model.empty if models.empty?

      metamodel || raise Diagnostics::SheetError.new(models.first[0].position, "'define model' needs a 'define metamodel'")
      merged = nil.as(JSON::Any?)
      first = nil.as(String?)
      models.each do |source, folder|
        documents(source, folder).each do |shown, text, origin|
          json = parse(text, shown, origin)
          first ||= shown
          merged ? Domain::Merge.merge(merged, json, metamodel) : (merged = json)
        end
      end

      return Domain::Model.empty unless merged

      begin
        Domain::Model.from_json(merged, metamodel).tap(&.source=(first.to_s))
      rescue error : ArgumentError
        raise Diagnostics::ModelError.new(first.to_s, error.message.to_s)
      end
    end

    private def metamodel : Domain::Metamodel?
      source, folder = @sources.reverse.find { |source, _| source.kind == Parsing::DefineParser::METAMODEL } || return nil
      shown, text, origin = read(source, folder)
      json = parse(text, shown, origin)

      begin
        Domain::Metamodel.from_json(json)
      rescue error : ArgumentError
        raise Diagnostics::ModelError.new(shown, error.message.to_s)
      end
    end

    # The file shown in errors, its text and, for inline JSON, where it starts.
    private def read(source : Syntax::Source, folder : Path) : {String, String, Position?}
      documents(source, folder).first? || raise Diagnostics::SheetError.new(source.position, "no file for 'define #{source.kind}'")
    end

    # A glob `src` reads every file it matches, in path order; nothing is fine.
    private def documents(source : Syntax::Source, folder : Path) : Array({String, String, Position?})
      if json = source.json
        return [{json.position.file, json.text, json.position.as(Position?)}]
      end

      src = source.src.not_nil!
      return Paths.glob(src.text, folder, @libs).map { |file| document(file) } if src.text.includes?(Bundle::ANY)

      path = Paths.resolve(src.text, folder, @libs)
      raise Diagnostics::SheetError.new(src.position, "no file '#{src.text}'") unless path && File.file?(path)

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

      raise Diagnostics::SheetError.new(Position.new(shown, line, column), error.message.to_s.sub(WHERE, ""))
    end
  end
end
