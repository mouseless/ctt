module Ctt::Trees
  struct Id
    HASH_OFFSET = 0xcbf29ce484222325_u64
    HASH_PRIME  =      0x100000001b3_u64
    HASH_MIX_1  = 0xff51afd7ed558ccd_u64
    HASH_MIX_2  = 0xc4ceb9fe1a85ec53_u64

    SEPARATOR   = '/'
    QUOTE       = '`'
    QUOTE_TWICE = "``"

    FIRST_NUMBER = 1

    def self.generate(place : String) : Id
      new(GENERATED_PREFIX + digest(place).to_s(16).rjust(GENERATED_DIGITS, '0'), generated: true)
    end

    private def self.digest(text : String) : UInt64
      hash = HASH_OFFSET
      text.each_byte { |byte| hash = (hash ^ byte) &* HASH_PRIME }
      hash = (hash ^ (hash >> 33)) &* HASH_MIX_1
      hash = (hash ^ (hash >> 33)) &* HASH_MIX_2

      hash ^ (hash >> 33)
    end

    def self.placed(owner : String?, attribute_key : String?, item : Int32?, & : Id -> Bool) : Id
      place = "#{owner}/#{attribute_key}"
      item.try { |number| place += "/#{number}" }
      generated = generate(place)
      again = 0
      while yield generated
        again += 1
        generated = generate("#{place}/#{again}")
      end

      generated
    end

    def self.joined(owner : String?, own : String) : String
      owner.presence ? "#{owner}#{SEPARATOR}#{own}" : own
    end

    def self.generated?(text : String) : Bool
      text.size == GENERATED_PREFIX.size + GENERATED_DIGITS && text.matches?(GENERATED_PATTERN)
    end

    def self.generated_part?(ref_id : String) : Bool
      parts(ref_id).any? { |part| generated?(part) }
    end

    def self.quoted?(written : String) : Bool
      written.size > 1 && written.starts_with?(QUOTE) && written.ends_with?(QUOTE)
    end

    def self.unquoted(written : String) : String?
      unless quoted?(written)
        return written.includes?(QUOTE) ? nil : written
      end

      inside = written[1...-1]
      return if inside.gsub(QUOTE_TWICE, "").includes?(QUOTE)

      inside.gsub(QUOTE_TWICE, QUOTE)
    end

    def self.parts(ref_id : String) : Array(String)
      found = [] of String
      start = 0
      quoted = false
      ref_id.each_char_with_index do |char, index|
        if char == QUOTE
          quoted = !quoted
        elsif char == SEPARATOR && !quoted
          found << ref_id[start...index]
          start = index + 1
        end
      end

      found << ref_id[start..]
    end

    def self.canonical(ref_id : String) : String?
      return ref_id unless ref_id.includes?(QUOTE)

      parts(ref_id).map { |part| new(unquoted(part) || return).quoted }.join(SEPARATOR)
    end

    def self.shortest(ids : Array(Id)) : Hash(String, String)
      texts = ids.select(&.generated?).map(&.text).uniq.sort
      least = GENERATED_PREFIX.size + GENERATED_SHOWN
      texts.each_with_index.to_h do |text, index|
        neighbours = [index > 0 ? texts[index - 1] : nil, texts[index + 1]?].compact
        shared = neighbours.max_of? { |other| common(text, other) } || 0

        {text, text[0, Math.min(text.size, Math.max(least, shared + 1))]}
      end
    end

    private def self.common(one : String, other : String) : Int32
      size = 0
      while size < one.size && size < other.size && one[size] == other[size]
        size += 1
      end

      size
    end

    getter text : String
    getter? generated : Bool

    def initialize(
      @text : String,
      @generated : Bool = false,
    )
    end

    def quoted : String
      return text unless text.includes?(SEPARATOR) || text.includes?(QUOTE)

      "#{QUOTE}#{text.gsub(QUOTE, QUOTE_TWICE)}#{QUOTE}"
    end

    def to_s(io : IO) : Nil
      io << text
    end
  end
end
