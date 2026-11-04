require "../diagnostics/collecting"

module Bake::Loading
  # Everything an entry sheet reads, in import order.
  class Bundle
    include Diagnostics::Collecting

    EXTENSION = ".bake"
    ANY       = "*"
    ANY_DEPTH = "**"
    getter definitions = [] of Syntax::AnnotationDefinition
    getter layers = [] of Syntax::LayerEntry
    getter targets = [] of Syntax::Target
    getter settings = [] of {Syntax::Setting, Path}
    getter sources = [] of {Syntax::Source, Path}
    getter exports = [] of Syntax::Setting
    # What parsing skipped, as warnings.
    getter warnings = [] of Diagnostics::Diagnostic
    getter sheet_count = 0
    getter parse_time = Time::Span.zero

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
      sheet, errors = Parsing::Parser.parse_all(text, path.relative_to(@base).to_posix.to_s)
      @errors.concat(errors)
      @warnings.concat(sheet.warnings)
      @parse_time += Time.instant - started
      @definitions.concat(sheet.annotations)
      sheet.items.each do |item|
        case item
        in Syntax::Target      then @targets << item
        in Syntax::LayerEntry  then @layers << item
        in Syntax::ConfigBlock then item.settings.each { |setting| @settings << {setting, path.parent} }
        in Syntax::Import      then checking { import(item, path.parent) }
        in Syntax::Source      then @sources << {item, path.parent}
        in Syntax::ExportBlock then checking { export(item, path) }
        end
      end
    end

    # Only the entry sheet, read first, exports.
    private def export(block : Syntax::ExportBlock, sheet : Path) : Nil
      raise ExportInImportError.new(block.position) unless sheet == @read.first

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
        raise MissingSheetError.new(item.position, item.path, searched: !Paths.relative?(item.path))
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
