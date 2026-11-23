module Ctt::Domain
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
