module Bake::Domain
  # Every name as a number, so matching compares numbers: names that find
  # each other (`order-line`, `OrderLine`) share one.
  module Names
    @@ids = {} of String => Int32

    def self.id(name : String) : Int32
      key = name.delete('-').downcase
      @@ids[key] ||= @@ids.size
    end
  end
end
