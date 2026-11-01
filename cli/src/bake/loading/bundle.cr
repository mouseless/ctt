module Bake::Loading
  # Everything an entry sheet reads, in import order.
  class Bundle
    EXTENSION = ".bake"
    ANY       = "*"
    ANY_DEPTH = "**"
    getter definitions = [] of Syntax::AnnotationDefinition
    getter layers = [] of Syntax::LayerEntry
    getter targets = [] of Syntax::Target
    getter settings = [] of {Syntax::Setting, Path}
    getter sources = [] of {Syntax::Source, Path}
    getter exports = [] of Syntax::Setting
    getter sheet_count = 0
    getter parse_time = Time::Span.zero

    SEARCHED = "in the search paths"

    def self.load(entry : String, relative_to : String = Dir.current, libs : Array(Path) = [] of Path) : Bundle
      bundle = new(Path[relative_to].expand, libs)
      bundle.read(Path[entry].expand)

      bundle
    end

    def initialize(@base : Path, @libs : Array(Path))
      @read = Set(Path).new
    end

    protected def read(path : Path) : Nil
      @read << path
      @sheet_count += 1
      text = File.read(path)
      started = Time.instant
      sheet = Parsing::Parser.parse(text, path.relative_to(@base).to_posix.to_s)
      @parse_time += Time.instant - started
      @definitions.concat(sheet.annotations)
      sheet.items.each do |item|
        case item
        in Syntax::Target      then @targets << item
        in Syntax::LayerEntry  then @layers << item
        in Syntax::ConfigBlock then item.settings.each { |setting| @settings << {setting, path.parent} }
        in Syntax::Import      then import(item, path.parent)
        in Syntax::Source      then @sources << {item, path.parent}
        in Syntax::ExportBlock then export(item, path)
        end
      end
    end

    # Only the entry sheet, read first, exports.
    private def export(block : Syntax::ExportBlock, sheet : Path) : Nil
      raise Diagnostics::SheetError.new(block.position, "only the entry sheet exports") unless sheet == @read.first

      @exports.concat(block.settings)
    end

    private def import(item : Syntax::Import, folder : Path) : Nil
      sheets_for(item, folder).each { |path| read(path) unless @read.includes?(path) }
    end

    private def sheets_for(item : Syntax::Import, folder : Path) : Array(Path)
      text = with_extension(item.path)
      return Paths.glob(text, folder, @libs) if item.path.includes?(ANY)

      path = Paths.resolve(text, folder, @libs)
      unless path && File.file?(path)
        raise Diagnostics::SheetError.new(item.position, "no sheet '#{item.path}'") if Paths.relative?(item.path)
        raise Diagnostics::SheetError.new(item.position, "no sheet '#{item.path}' #{SEARCHED}", Diagnostics::AddSearchPath.new)
      end

      [path]
    end

    private def with_extension(path : String) : String
      return path if path.ends_with?(EXTENSION)
      return "#{path}/#{ANY}#{EXTENSION}" if path.ends_with?(ANY_DEPTH)

      "#{path}#{EXTENSION}"
    end
  end
end
