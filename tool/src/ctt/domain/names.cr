module Ctt::Domain
  # Every name as a number, so matching compares numbers: names that find
  # each other (`order-line`, `OrderLine`) share one.
  #
  # Each name as written is remembered too, so asking again, as matching
  # does per candidate, builds no key. Only names come here, never data, so
  # both stay small.
  module Names
    @@ids = {} of String => Int32
    @@written = {} of String => Int32

    def self.id(name : String) : Int32
      @@written[name] ||= begin
        key = Naming.key(name)
        @@ids[key] ||= @@ids.size
      end
    end
  end
end
