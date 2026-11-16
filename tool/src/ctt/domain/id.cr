module Ctt::Domain
  # A node's ID: given by the tree or a rule, or generated from where the
  # node is, `x` and 16 hex digits, the same tree giving the same IDs.
  struct Id
    GENERATED_PREFIX = "x"
    GENERATED_DIGITS = 16
    # Hex digits a generated ID shows at least.
    GENERATED_SHOWN = 6
    # What a selector's `#x` names when it may be a generated ID's prefix.
    GENERATED_PATTERN = Regex.new("\\A#{GENERATED_PREFIX}[0-9a-f]{#{GENERATED_SHOWN},#{GENERATED_DIGITS}}\\z")

    # FNV-1a's, then MurmurHash3's finishing mix.
    HASH_OFFSET = 0xcbf29ce484222325_u64
    HASH_PRIME  =      0x100000001b3_u64
    HASH_MIX_1  = 0xff51afd7ed558ccd_u64
    HASH_MIX_2  = 0xc4ceb9fe1a85ec53_u64

    getter text : String
    getter? generated : Bool

    def initialize(@text : String, @generated : Bool = false)
    end

    # Hashed from a node's place: its owner's ref ID, attribute and index.
    def self.generate(place : String) : Id
      new(GENERATED_PREFIX + digest(place).to_s(16).rjust(GENERATED_DIGITS, '0'), generated: true)
    end

    # FNV-1a, finished by MurmurHash3's mix, so near places hash far apart.
    private def self.digest(text : String) : UInt64
      hash = HASH_OFFSET
      text.each_byte { |byte| hash = (hash ^ byte) &* HASH_PRIME }
      hash = (hash ^ (hash >> 33)) &* HASH_MIX_1
      hash = (hash ^ (hash >> 33)) &* HASH_MIX_2

      hash ^ (hash >> 33)
    end

    # A ref ID's last ID and what comes before it, at its last '/' outside
    # backticks.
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

    # A ref ID's separator, and the quote around an ID holding one.
    SEPARATOR = '/'
    QUOTE     = '`'

    # As a ref ID writes it: in backticks when it holds a '/', as is
    # otherwise.
    def quoted : String
      text.includes?(SEPARATOR) ? "#{QUOTE}#{text}#{QUOTE}" : text
    end

    # As people read it: a generated ID cut to the shortest prefix no other
    # generated ID among `siblings` shares, `GENERATED_SHOWN` digits at least.
    # Each generated ID among `ids` shortened to the digits telling it apart
    # from the others: one more than the longest prefix it shares with a
    # neighbour in sorted order, `GENERATED_SHOWN` digits at least.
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

    def shown(siblings : Array(Id)) : String
      return quoted unless generated?

      others = siblings.select { |other| other.generated? && other != self }.map(&.text)
      size = GENERATED_PREFIX.size + GENERATED_SHOWN
      while size < text.size && others.any?(&.starts_with?(text[0, size]))
        size += 1
      end

      text[0, size]
    end

    # Whether one ID of a ref ID, or a selector's `#x`, as written, is this
    # one; a generated one by a prefix of `GENERATED_SHOWN` digits at least.
    def written?(written : String) : Bool
      return written == quoted unless generated?

      written.size >= GENERATED_PREFIX.size + GENERATED_SHOWN && text.starts_with?(written)
    end

    # Whether a name could be a generated ID's prefix, so it may match nodes
    # no index of given IDs holds.
    def self.prefix?(name : String) : Bool
      name.matches?(GENERATED_PATTERN)
    end

    def to_s(io : IO) : Nil
      io << text
    end
  end
end
