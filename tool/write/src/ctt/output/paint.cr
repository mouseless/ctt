require "colorize"
require "uri"

module Ctt::Output
  class Paint
    LINK_DEFAULT = "file://{host}{path}"

    STRIKE_OPEN  = "X "
    STRIKE_CLOSE = " X"

    ARROW       = "→"
    ARROW_PLAIN = "->"

    ATTACHED       = "╰┄"
    ATTACHED_PLAIN = "L.."

    def self.plain : Paint
      new(false, Path[Dir.current])
    end

    @lines = {} of String => Array(String)

    getter? enabled : Bool

    def initialize(
      @enabled : Bool, @base : Path,
      @link_format : String = LINK_DEFAULT,
    )
    end

    def arrow : String
      @enabled ? ARROW : ARROW_PLAIN
    end

    def attached : String
      @enabled ? ATTACHED : ATTACHED_PLAIN
    end

    def style(
      text : String,
      fore : Colorize::ColorANSI = :default,
      *,
      bold = false,
      italic = false,
      strike = false,
    ) : String
      return text unless @enabled

      styled = text.colorize.fore(fore)
      styled = styled.bold if bold
      styled = styled.italic if italic
      styled = styled.mode(:strikethrough) if strike

      styled.toggle(true).to_s
    end

    def runs(pieces : Array({String, Bool}), & : String, Bool -> String) : String
      pieces.chunk_while { |one, other| one[1] == other[1] }.join do |run|
        yield run.join(&.[0]), run.first[1]
      end
    end

    def gray(text : String) : String
      style(text, :dark_gray)
    end

    def link(shown : String, position : Position) : String
      link(shown, position.file, position.line, position.column)
    end

    def link(shown : String, file : String, line : Int32?, column : Int32?) : String
      return shown unless @enabled

      url = @link_format
        .gsub("{host}", System.hostname)
        .gsub("{path}", url_path(file))
        .gsub("{line}", (line || 1).to_s)
        .gsub("{column}", (column || 1).to_s)

      "\e]8;;#{url}\e\\#{shown}\e]8;;\e\\"
    end

    def source_line(file : String, line : Int32) : String?
      lines = @lines[file] ||= File.read_lines((@base / file).expand)

      lines[line - 1]?.try(&.chomp('\r'))
    rescue File::Error | IO::Error
      nil
    end

    private def url_path(file : String) : String
      path = (@base / file).expand.to_posix.to_s.lchop('/')

      String.build do |io|
        io << '/'
        URI.encode(path, io) { |byte| URI.unreserved?(byte) || byte.unsafe_chr.in?('/', ':') }
      end
    end

    def struck(indent : String, segments : Array({String, Position?})) : String
      return indent[...-STRIKE_OPEN.size] + STRIKE_OPEN + segments.join(&.[0]) + STRIKE_CLOSE unless @enabled

      indent + segments.join do |text, position|
        shown = style(text, :dark_gray, strike: true)
        position ? link(shown, position) : shown
      end
    end
  end
end
