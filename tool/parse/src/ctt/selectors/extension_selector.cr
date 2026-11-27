require "./simple_selector"
require "./attribute_reader"

module Ctt::Selectors
  struct ExtensionSelector < SimpleSelector
    include AttributeReader

    def to_s(io : IO) : Nil
      io << '.' << name
    end
  end
end
