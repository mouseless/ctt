require "colorize"
require "uri"

module Ctt::Output
  # Styles text for a terminal, or leaves it plain: strikethrough becomes
  # `X … X` and links disappear.
  class Paint
    DEFAULT_LINK = "file://{host}{path}"
    STRIKE_OPEN  = "X "
    STRIKE_CLOSE = " X"
    ARROW        = "→"
    PLAIN_ARROW  = "->"

    def self.plain : Paint
      new(false, Path[Dir.current])
    end

    getter? enabled : Bool

    def initialize(@enabled : Bool, @base : Path, @link_format : String = DEFAULT_LINK)
    end

    # Plain output stays ASCII.
    def arrow : String
      @enabled ? ARROW : PLAIN_ARROW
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

    # Pieces of text, each run of pieces sharing a flag joined and styled
    # as one.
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

    # A file's line, counted from 1, as it reads; none when it doesn't.
    def source_line(file : String, line : Int32) : String?
      File.read_lines((@base / file).expand)[line - 1]?.try(&.chomp('\r'))
    rescue File::Error | IO::Error
      nil
    end

    # A file's path as a URL writes it: `/` between parts, and one before a
    # Windows drive, `/D:/a/main.ctts`.
    private def url_path(file : String) : String
      path = (@base / file).expand
      return URI.encode_path(path.to_s) unless drive = path.drive

      "/#{drive}#{URI.encode_path(path.to_posix.to_s.lchop(drive.to_s))}"
    end

    # Plain output puts the opening `X ` inside the indent, so the line stays
    # aligned with its neighbours.
    def struck(indent : String, segments : Array({String, Position?})) : String
      return indent[...-STRIKE_OPEN.size] + STRIKE_OPEN + segments.join(&.[0]) + STRIKE_CLOSE unless @enabled

      indent + segments.join do |text, position|
        shown = style(text, :dark_gray, strike: true)
        position ? link(shown, position) : shown
      end
    end
  end
end
