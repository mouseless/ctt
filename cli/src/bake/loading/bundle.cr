require "../diagnostics/collecting"

module Bake::Loading
  # Everything an entry sheet reads, in require order.
  class Bundle
    include Diagnostics::Collecting

    # TEMP: `.bake` until every sheet has moved to `.ctts`.
    EXTENSIONS = {".bake", ".ctts"}
    ANY_DEPTH  = "**"
    getter layers = [] of Syntax::LayerEntry
    getter targets = [] of Syntax::Target
    getter settings = [] of {Syntax::Setting, Path}
    getter sources = [] of {Syntax::Source, Path}
    getter exports = [] of Syntax::Export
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
      sheet.items.each do |item|
        case item
        in Syntax::Target      then @targets << item
        in Syntax::LayerEntry  then @layers << item
        in Syntax::ConfigBlock then item.settings.each { |setting| @settings << {setting, path.parent} }
        in Syntax::Require     then checking { require_sheets(item, path.parent) }
        in Syntax::Source      then @sources << {item, path.parent}
        in Syntax::Export      then @exports << item
        end
      end
    end

    private def require_sheets(item : Syntax::Require, folder : Path) : Nil
      sheets_for(item, folder).each { |path| read(path) unless @read.includes?(path) }
    end

    private def sheets_for(item : Syntax::Require, folder : Path) : Array(Path)
      texts = with_extension(item.path)
      return texts.flat_map { |text| Paths.glob(text, folder, @libs) }.sort! if Paths.glob?(item.path)

      path = texts.compact_map { |text| Paths.resolve(text, folder, @libs) }.find { |found| File.file?(found) }
      raise MissingFileError.new(item.position, item.path, searched: !Paths.relative?(item.path)) unless path

      [path]
    end

    private def with_extension(path : String) : Array(String)
      return [path] if EXTENSIONS.any? { |extension| path.ends_with?(extension) }
      return EXTENSIONS.map { |extension| "#{path}/#{Paths::ANY}#{extension}" }.to_a if path.ends_with?(ANY_DEPTH)

      EXTENSIONS.map { |extension| "#{path}#{extension}" }.to_a
    end
  end
end
