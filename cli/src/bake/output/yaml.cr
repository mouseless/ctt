module Bake::Output
  # Writes JSON data as YAML: block style, with a map or list of plain values
  # kept on one line when it fits. A string YAML could read as something else
  # (`yes`, `1.10`, `#order`) is quoted, as JSON, which YAML reads alike.
  module Yaml
    WIDTH     = 80
    WORDS     = {"true", "false", "null", "yes", "no", "on", "off", "y", "n", "~"}
    STRUCTURE = {',', '[', ']', '{', '}', '"'}

    def self.render(value : JSON::Any) : String
      String.build { |io| block(io, value, 0) }
    end

    # A map or list at `indent`, one entry per line; nested ones go below
    # their key, a list's dashes lined up with it, or after a list's `- `.
    private def self.block(io : IO, value : JSON::Any, indent : Int32) : Nil
      if hash = value.as_h?
        hash.each do |key, item|
          head = "#{" " * indent}#{scalar(key)}:"
          if inline?(item, head.size + 1)
            io << head << ' ' << inline(item) << '\n'
          else
            io << head << '\n'
            block(io, item, item.as_a? ? indent : indent + 2)
          end
        end
      elsif array = value.as_a?
        array.each do |item|
          head = "#{" " * indent}- "
          next io << head << inline(item) << '\n' if inline?(item, head.size)

          nested = String.build { |inner| block(inner, item, indent + 2) }
          io << head << nested.lchop(" " * (indent + 2))
        end
      end
    end

    # A plain value, an empty map or list, or one of plain values that fits.
    private def self.inline?(value : JSON::Any, used : Int32) : Bool
      items = value.as_h?.try(&.values) || value.as_a? || return true
      return true if items.empty?

      items.all? { |item| item.as_h?.nil? && item.as_a?.nil? } && used + inline(value).size <= WIDTH
    end

    private def self.inline(value : JSON::Any) : String
      if hash = value.as_h?
        hash.empty? ? "{}" : "{ #{hash.join(", ") { |key, item| "#{scalar(key)}: #{inline(item)}" }} }"
      elsif array = value.as_a?
        "[#{array.join(", ") { |item| inline(item) }}]"
      else
        scalar(value.raw)
      end
    end

    private def self.scalar(raw) : String
      case raw
      when Nil    then "null"
      when String then plain?(raw) ? raw : raw.to_json
      else             raw.to_s
      end
    end

    # Starts with a letter, holds nothing YAML reads as structure (`: `, ` #`,
    # a trailing `:`, quotes, or `,[]{}` inside an inline list), and isn't a
    # word YAML gives a meaning.
    private def self.plain?(text : String) : Bool
      return false unless text[0]?.try(&.ascii_letter?)
      return false if text.ends_with?(' ') || text.ends_with?(':') || text.includes?(": ") || text.includes?(" #")
      return false if text.each_char.any? { |char| STRUCTURE.includes?(char) || char.control? }

      !WORDS.includes?(text.downcase)
    end
  end
end
