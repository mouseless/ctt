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
    getter sheet_count = 0

    def self.load(entry : String, relative_to : String = Dir.current) : Bundle
      bundle = new(Path[relative_to].expand)
      bundle.read(Path[entry].expand)

      bundle
    end

    def initialize(@base : Path)
      @read = Set(Path).new
    end

    protected def read(path : Path) : Nil
      @read << path
      @sheet_count += 1
      sheet = Parsing::Parser.parse(File.read(path), path.relative_to(@base).to_posix.to_s)
      @definitions.concat(sheet.annotations)
      sheet.items.each do |item|
        case item
        in Syntax::Target      then @targets << item
        in Syntax::LayerEntry  then @layers << item
        in Syntax::ConfigBlock then item.settings.each { |setting| @settings << {setting, path.parent} }
        in Syntax::Import      then import(item, path.parent)
        end
      end
    end

    private def import(item : Syntax::Import, folder : Path) : Nil
      sheets_for(item, folder).each { |path| read(path) unless @read.includes?(path) }
    end

    private def sheets_for(item : Syntax::Import, folder : Path) : Array(Path)
      path = (folder / with_extension(item.path)).expand
      return Dir.glob(path.to_s).sort!.map { |match| Path[match] } if item.path.includes?(ANY)
      raise Diagnostics::SheetError.new(item.position, "no sheet '#{item.path}'") unless File.file?(path)

      [path]
    end

    private def with_extension(path : String) : String
      return path if path.ends_with?(EXTENSION)
      return "#{path}/#{ANY}#{EXTENSION}" if path.ends_with?(ANY_DEPTH)

      "#{path}#{EXTENSION}"
    end
  end
end
