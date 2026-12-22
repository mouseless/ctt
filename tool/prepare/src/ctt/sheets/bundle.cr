require "../diagnostics/collecting"

module Ctt::Sheets
  class Bundle
    include Diagnostics::Collecting

    EXTENSION = ".ctts"

    def self.load(
      entry : String,
      relative_to : String = Dir.current,
      libs : Array(Path) = [] of Path,
    ) : Bundle
      bundle = new(Path[relative_to].expand, libs)
      bundle.read(Path[entry].expand)

      bundle
    end

    @inputs = Hash(Trees::TreeName, Array({Syntax::TreeInput, Path})).new do |inputs, tree|
      inputs[tree] = [] of {Syntax::TreeInput, Path}
    end

    getter layers = [] of Syntax::LayerEntry
    getter rules = [] of Syntax::Rules
    getter settings = [] of {Syntax::Setting, Path}
    getter custom_attributes = [] of Syntax::CustomAttribute
    getter exports = [] of Syntax::Export | Syntax::ExportRules
    getter warnings = [] of Diagnostics::Diagnostic
    getter sheet_count = 0
    getter sheets_read = [] of String
    getter parse_time = Time::Span.zero

    def initialize(@base : Path, @libs : Array(Path))
      @read = Set(Path).new
    end

    def inputs(tree : Trees::TreeName) : Array({Syntax::TreeInput, Path})
      @inputs[tree]
    end

    protected def read(path : Path) : Nil
      @read << path
      @sheet_count += 1
      text = File.read(path).lchop('\uFEFF')
      started = Time.instant
      shown = path.shown_from(@base)
      @sheets_read << shown
      sheet, errors = Parsing::Parser.new(text, shown).parse_all
      @errors.concat(errors)
      @warnings.concat(sheet.warnings)
      @parse_time += Time.instant - started
      sheet.items.each do |item|
        case item
        in Syntax::Rules      then @rules << item
        in Syntax::LayerEntry then @layers << item
        in Syntax::ConfigBlock
          item.settings.each { |setting| @settings << {setting, path.parent} }
          @custom_attributes.concat(item.custom_attributes)
        in Syntax::Require                     then checking { require_sheets(item, path.parent) }
        in Syntax::TreeInput                   then @inputs[Trees::TreeName.of(item.tree)] << {item, path.parent}
        in Syntax::Export, Syntax::ExportRules then @exports << item
        end
      end
    end

    private def require_sheets(item : Syntax::Require, folder : Path) : Nil
      sheets_for(item, folder).each { |path| read(path) unless @read.includes?(path) }
    end

    private def sheets_for(item : Syntax::Require, folder : Path) : Array(Path)
      text = with_extension(item.path)
      return SheetPath.new(text, folder, @libs).glob if SheetPath.glob?(item.path)

      searched = !SheetPath.relative?(item.path)
      path = SheetPath.new(text, folder, @libs).file ||
             raise MissingFileError.new(item.position, item.path, searched: searched)

      [path]
    end

    private def with_extension(path : String) : String
      return path if path.ends_with?(EXTENSION)
      return "#{path}/#{SheetPath::ANY}#{EXTENSION}" if path.ends_with?(SheetPath::DEEP)

      "#{path}#{EXTENSION}"
    end
  end
end
