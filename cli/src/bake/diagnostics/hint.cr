require "levenshtein"

module Bake::Diagnostics
  module Hint
    DISTANCE = 2

    # "; did you mean 'model'?" when a candidate is close enough, else "".
    def self.for(name : String, candidates : Enumerable(String)) : String
      match = Levenshtein.find(name, candidates.to_a, DISTANCE)
      match ? "; did you mean '#{match}'?" : ""
    end
  end
end
