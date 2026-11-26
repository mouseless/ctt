module Ctt::Trees
  struct Id
    GENERATED_PREFIX  = "x"
    GENERATED_DIGITS  = 16
    GENERATED_SHOWN   =  6
    GENERATED_PATTERN = Regex.new("\\A#{GENERATED_PREFIX}[0-9a-f]{#{GENERATED_SHOWN},#{GENERATED_DIGITS}}\\z")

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

    def self.split_last(ref_id : String) : {String?, String}
      cut = nil
      quoted = false
      ref_id.each_char_with_index do |char, index|
        if char == QUOTE
          quoted = !quoted
        elsif char == SEPARATOR && !quoted
          cut = index
        end
      end
      return {nil, ref_id} unless cut

      {ref_id[0, cut], ref_id[cut + 1..]}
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

    def self.prefix?(name : String) : Bool
      name.matches?(GENERATED_PATTERN)
    end

    getter text : String
    getter? generated : Bool

    def initialize(
      @text : String,
      @generated : Bool = false,
    )
    end

    def quoted : String
      text.includes?(SEPARATOR) ? "#{QUOTE}#{text}#{QUOTE}" : text
    end

    def written?(written : String) : Bool
      return written == quoted unless generated?

      written.size >= GENERATED_PREFIX.size + GENERATED_SHOWN && text.starts_with?(written)
    end

    def to_s(io : IO) : Nil
      io << text
    end
  end
end
