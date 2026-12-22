module Ctt::Sheets
  struct SheetPath
    RELATIVE = {"./", "../", "/"}

    DEEP = "**"

    LITERAL = {'?', '[', ']', '{', '}', '\\'}

    def self.relative?(text : String) : Bool
      RELATIVE.any? { |prefix| text.starts_with?(prefix) }
    end

    def self.wildcards(text : String) : Int32
      text.gsub(DEEP, ANY).count(ANY)
    end

    def initialize(@text : String, @folder : Path, @libs : Array(Path))
    end

    def captures(file : Path) : Array(String)
      candidates.each do |pattern|
        found = pattern_captures(pattern, file)
        return found unless found.empty?
      end

      raise "BUG: no candidate of #{@text} matches #{file}"
    end

    def candidates : Array(Path)
      candidates(@text)
    end

    def file : Path?
      candidates.find { |path| File.exists?(path) }.try { |path| path if File.file?(path) }
    end

    def glob : Array(Path)
      text = @text.ends_with?(DEEP) ? "#{@text}/*" : @text
      candidates(text).each do |pattern|
        matches = Dir.glob(escaped(pattern.to_posix.to_s)).select { |match| File.file?(match) }.sort!
        return matches.map { |match| Path[match] } unless matches.empty?
      end

      [] of Path
    end

    private def candidates(text : String) : Array(Path)
      return [Path[text].expand] if Path[text].absolute?
      return [(@folder / text).expand] if SheetPath.relative?(text)

      @libs.map { |dir| (dir / text).expand }
    end

    private def escaped(pattern : String) : String
      String.build do |io|
        pattern.each_char do |char|
          io << '\\' if LITERAL.includes?(char)
          io << char
        end
      end
    end

    private def pattern_captures(pattern : Path, file : Path) : Array(String)
      found = capturing(pattern.to_posix.to_s).match(file.to_posix.to_s) || return [] of String

      (1...found.size).map { |group| found[group]? || "" }
    end

    private def capturing(pattern : String) : Regex
      regex = String.build do |io|
        io << "\\A"
        index = 0
        while index < pattern.size
          if pattern[index..].starts_with?("#{DEEP}/")
            io << "(?:(.*)/)?"
            index += DEEP.size + 1
          elsif pattern[index..].starts_with?(DEEP)
            io << "(.*)"
            index += DEEP.size
          elsif pattern[index..].starts_with?(ANY)
            io << "([^/]*)"
            index += ANY.size
          else
            io << Regex.escape(pattern[index].to_s)
            index += 1
          end
        end

        io << "\\z"
      end

      Regex.new(regex)
    end
  end
end
