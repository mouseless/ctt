module Ctt::Trees
  struct Id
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
  end
end
