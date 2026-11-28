module Ctt::Trees
  struct Id
    HASH_OFFSET = 0xcbf29ce484222325_u64
    HASH_PRIME  =      0x100000001b3_u64
    HASH_MIX_1  = 0xff51afd7ed558ccd_u64
    HASH_MIX_2  = 0xc4ceb9fe1a85ec53_u64

    SEPARATOR = '/'
    QUOTE     = '`'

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
      text.includes?(SEPARATOR) ? "#{QUOTE}#{text.gsub(QUOTE, "#{QUOTE}#{QUOTE}")}#{QUOTE}" : text
    end

    def to_s(io : IO) : Nil
      io << text
    end
  end
end
